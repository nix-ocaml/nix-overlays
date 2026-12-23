const {exec} = require("child_process");
const {readFileSync} = require("fs");
const {promisify} = require("util");
const {get_json, with_retry} = require("./request.js");

async function update_flake() {
  const revision = () => JSON.parse(readFileSync("flake.lock", "utf8"))
    .nodes.nixpkgs.locked.rev;
  const previous = revision();
  await promisify(exec)("nix flake update");
  return [{sha: previous}, {sha: revision()}];
}

async function get_revisions() {
  const response = await get_json(
    "https://prometheus.nixos.org/api/v1/query?query=channel_revision");
  if (response.status !== "success" || !Array.isArray(response.data?.result)) {
    throw new Error(`Invalid channel response from prometheus.nixos.org: ${JSON.stringify(response)}`);
  }
  return ["nixos-unstable", "nixos-unstable-small"].map((channel) => {
    const revision = response.data.result.find((d) => d.metric?.channel === channel);
    if (!revision?.metric?.revision) {
      throw new Error(`prometheus.nixos.org returned no revision for ${channel}`);
    }
    return revision;
  });
}

const get_newest = (github, revisions) => {
  const commits = revisions.map(({metric}) => with_retry(() =>
    github.rest.repos.getCommit({
      owner: "NixOS", repo: "nixpkgs", ref: metric.revision,
      request: { retries: 0, timeout: 30000 },
    })).then(({data}) => data));

  return Promise.all(commits).then(([ big, small ]) => {
    const big_date = new Date(big.commit.committer.date);
    const small_date = new Date(small.commit.committer.date);
    if (big_date > small_date) {
      return {
        date : big_date,
        sha : big.sha,
        channel : "nixos-unstable",
      };
    } else {
      return {
        date : small_date,
        sha : small.sha,
        channel : "nixos-unstable-small",
      };
    }
  });
};

function get_commits(
  github,
  sha1,
  sha2,
  page = 1,
  prev_commits = { commits: {}, files: [] }
) {
  return with_retry(() => github.rest.repos.compareCommitsWithBasehead({
    owner: "NixOS", repo: "nixpkgs", basehead: `${sha1}...${sha2}`,
    per_page: 100, page,
    request: { retries: 0, timeout: 30000 },
  })).then(({data: res}) => {
    res.commits.forEach(commit => prev_commits.commits[commit.sha] = commit);
    const next_commits = {
      commits: prev_commits.commits,
      files: prev_commits.files.concat(res.files).filter(x => x != null),
    };
    if (res.commits.length < 100) {
      return next_commits;
    } else {
      return get_commits(github, sha1, sha2, page + 1, next_commits);
    }
  });
}

function ocaml_paths(files) {
  // These ocamlPackages directories have no "ocaml" component in their paths.
  const extra_dirs = [
    "pkgs/development/compilers/reason",
    "pkgs/applications/misc/stog",
  ];
  const paths = new Set();
  for (const {filename, previous_filename} of files) {
    for (const name of [filename, previous_filename]) {
      // Share a history query for everything under the first OCaml directory.
      const path = extra_dirs.find(dir => name?.startsWith(`${dir}/`))
        ?? name?.match(/^.*?ocaml[^/]*/i)?.[0];
      if (path) paths.add(path);
    }
  }
  // GitHub caps the comparison at 300 files. Check the main package paths
  // even when they fall beyond that limit.
  if (files.length === 300) {
    paths.add("pkgs/development/ocaml-modules");
    paths.add("pkgs/development/compilers/ocaml");
    paths.add("pkgs/top-level/ocaml-packages.nix");
    for (const dir of extra_dirs) paths.add(dir);
  }
  return paths;
}

async function get_ocaml_commits(github, sha1, sha2) {
  const comparison = await get_commits(github, sha1, sha2);
  const commits = Object.values(comparison.commits);
  if (!commits.length) return {commits: []};

  // Commits merged from other branches can predate the old pin. Start one
  // second earlier so the oldest commit is included in the history.
  const oldest = Math.min(...commits.map(c => Date.parse(c.commit.committer.date)));
  const since = new Date(oldest - 1000).toISOString();

  // GitHub builds blob_url from the comparison head or base. Use path
  // history at the new pin to identify the commits that changed each path.
  const touched = new Set();
  for (const path of ocaml_paths(comparison.files)) {
    for (let page = 1; ; page++) {
      const {data} = await with_retry(() => github.rest.repos.listCommits({
        owner: "NixOS", repo: "nixpkgs", sha: sha2, path, since,
        per_page: 100, page,
        request: { retries: 0, timeout: 30000 },
      }));
      for (const {sha} of data) touched.add(sha);
      if (data.length < 100) break;
    }
  }
  return {
    commits: commits.filter(({sha, commit}) =>
      touched.has(sha) || /ocaml/i.test(commit.message)),
  };
}

function escapeForGHActions(s) {
  // Escape `"` and `$` characters in a string to work around the following
  // `` ` `` and `'` seems to be problematic as well
  // issue:
  // https://github.com/repo-sync/pull-request/issues/27
  return s.replace(/\$/g, '\\$')
      .replace(/"/g, '\\"')
      .replace(/`/g, '\\`')
      .replace(/\'/g, '\\\'');
}

module.exports = {
  update_flake,
  get_revisions,
  get_newest,
  get_ocaml_commits,
  escapeForGHActions
}
