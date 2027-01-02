const assert = require("node:assert/strict");
const {test} = require("node:test");
const fs = require("node:fs");
const os = require("node:os");
const path = require("node:path");
const timers = require("node:timers/promises");
const {get_revisions, get_newest, get_ocaml_commits, update_flake} = require("./lib.js");

test("channel lookup reports missing revisions clearly", async (t) => {
  t.mock.method(global, "fetch", async () => Response.json({
    status: "success", data: {result: []},
  }));
  await assert.rejects(get_revisions(), /no revision for nixos-unstable/);
});

test("commit lookup uses the supplied authenticated client and recovers from rate limiting", async (t) => {
  t.mock.method(timers, "setTimeout", async () => {});
  t.mock.method(console, "warn", () => {});
  const calls = [];
  const github = {rest: {repos: {getCommit: async (options) => {
    calls.push(options);
    if (calls.length === 1) throw Object.assign(new Error("Rate limit exceeded"), {
      status: 403, response: {headers: {"retry-after": "1"}},
    });
    return {data: {sha: options.ref, commit: {committer: {
      date: options.ref === "big" ? "2026-11-16T10:00:00Z" : "2026-11-15T10:00:00Z",
    }}}};
  }}}};
  const result = await get_newest(github, ["big", "small"].map((revision) => ({metric: {revision}})));
  assert.equal(result.sha, "big");
  assert.equal(result.channel, "nixos-unstable");
  assert.equal(calls.length, 3);
  for (const call of calls) {
    assert.equal(call.owner, "NixOS");
    assert.equal(call.repo, "nixpkgs");
    assert.equal(call.request.retries, 0);
  }
});

function change(sha, message = "other change", date = "2026-12-21T09:00:00Z") {
  return {sha, commit: {message, committer: {date}}};
}

test("OCaml paths select their commits once, in comparison order, without the unrelated head", async () => {
  const pages = [];
  const history = [];
  const github = {rest: {repos: {
    compareCommitsWithBasehead: async (options) => {
      pages.push(options.page);
      assert.equal(options.basehead, "before...after");
      if (options.page === 1) return {data: {
        commits: Array.from({length: 100}, (_, i) => change(`sha-${i}`)),
        files: ["foo", "bar"].map((name) => ({
          filename: `pkgs/development/ocaml-modules/${name}/default.nix`,
          blob_url: `https://github.com/NixOS/nixpkgs/blob/after/pkgs/development/ocaml-modules/${name}/default.nix`,
        })),
      }};
      return {data: {commits: [
        change("both", "OCaml update", "2026-12-15T20:21:46Z"),
        change("message", "Update ocamlPackages"),
        change("after", "obfs4: update"),
      ]}};
    },
    listCommits: async (options) => {
      history.push(options.page);
      assert.equal(options.sha, "after");
      assert.equal(options.path, "pkgs/development/ocaml-modules");
      assert.ok(Date.parse(options.since) < Date.parse("2026-12-15T20:21:46Z"));
      if (options.page === 1) return {data: [
        {sha: "both"}, ...Array.from({length: 99}, (_, i) => ({sha: `old-${i}`})),
      ]};
      return {data: [{sha: "sha-2"}, {sha: "before"}]};
    },
  }}};
  const {commits} = await get_ocaml_commits(github, "before", "after");
  assert.deepEqual(pages, [1, 2]);
  assert.deepEqual(history, [1, 2]);
  assert.deepEqual(commits.map((commit) => commit.sha), ["sha-2", "both", "message"]);
});

test("removed and renamed OCaml paths work without blob URLs", async () => {
  const paths = [];
  const github = {rest: {repos: {
    compareCommitsWithBasehead: async () => ({data: {
      commits: [change("move"), change("remove")],
      files: [
        {filename: "pkgs/new.nix", previous_filename: "pkgs/OCaml.nix", status: "renamed"},
        {filename: "pkgs/compilers/ocaml/old.nix", status: "removed"},
      ],
    }}),
    listCommits: async ({path}) => {
      paths.push(path);
      return {data: [{sha: path === "pkgs/OCaml.nix" ? "move" : "remove"}]};
    },
  }}};
  const {commits} = await get_ocaml_commits(github, "before", "after");
  assert.deepEqual(paths, ["pkgs/OCaml.nix", "pkgs/compilers/ocaml"]);
  assert.deepEqual(commits.map((commit) => commit.sha), ["move", "remove"]);
});

test("Reason and Stog match by directory even without OCaml in the commit message", async () => {
  const paths = [];
  const github = {rest: {repos: {
    compareCommitsWithBasehead: async () => ({data: {
      commits: [change("reason", "reason: 3.17.3 → 3.18.0"), change("stog", "stog: update")],
      files: [
        {filename: "pkgs/development/compilers/reason/default.nix"},
        {filename: "pkgs/development/compilers/reason/rtop.nix"},
        {filename: "pkgs/new.nix", previous_filename: "pkgs/applications/misc/stog/default.nix"},
      ],
    }}),
    listCommits: async ({path}) => {
      paths.push(path);
      return {data: [{sha: path === "pkgs/development/compilers/reason" ? "reason" : "stog"}]};
    },
  }}};
  const {commits} = await get_ocaml_commits(github, "before", "after");
  assert.deepEqual(paths, ["pkgs/development/compilers/reason", "pkgs/applications/misc/stog"]);
  assert.deepEqual(commits.map(c => c.sha), ["reason", "stog"]);
});

test("unrelated changes need no path history requests", async () => {
  const github = {rest: {repos: {compareCommitsWithBasehead: async () => ({data: {
    commits: [change("after")],
    files: [
      {filename: "pkgs/by-name/du/dune/package.nix"},
      {filename: "pkgs/development/compilers/reason-other/default.nix"},
    ],
  }})}}};
  assert.deepEqual(await get_ocaml_commits(github, "before", "after"), {commits: []});
});

test("a capped file list still checks the main OCaml package paths", async () => {
  const paths = [];
  const github = {rest: {repos: {
    compareCommitsWithBasehead: async () => ({data: {
      commits: [change("mezzo", "mezzo: remove broken"), change("after")],
      files: Array.from({length: 300}, (_, i) => ({filename: `pkgs/by-name/${i}.nix`})),
    }}),
    listCommits: async ({path}) => {
      paths.push(path);
      return {data: path === "pkgs/top-level/ocaml-packages.nix" ? [{sha: "mezzo"}] : []};
    },
  }}};
  const {commits} = await get_ocaml_commits(github, "before", "after");
  assert.deepEqual(commits.map(c => c.sha), ["mezzo"]);
  assert.ok(paths.includes("pkgs/development/compilers/reason"));
  assert.ok(paths.includes("pkgs/applications/misc/stog"));
});

test("path history retries transient errors and propagates permanent failures", async (t) => {
  t.mock.method(timers, "setTimeout", async () => {});
  t.mock.method(console, "warn", () => {});
  const error = Object.assign(new Error("Forbidden"), {status: 403});
  let attempts = 0;
  const github = {rest: {repos: {
    compareCommitsWithBasehead: async () => ({data: {
      commits: [change("after")], files: [{filename: "pkgs/ocaml.nix"}],
    }}),
    listCommits: async () => {
      if (++attempts === 1) throw Object.assign(new Error("Bad Gateway"), {status: 502});
      throw error;
    },
  }}};
  await assert.rejects(get_ocaml_commits(github, "before", "after"), (actual) => actual === error);
  assert.equal(attempts, 2);
});

test("comparison errors are propagated instead of producing an incomplete PR", async () => {
  const error = Object.assign(new Error("Forbidden"), {status: 403});
  const github = {rest: {repos: {compareCommitsWithBasehead: async () => { throw error; }}}};
  await assert.rejects(get_ocaml_commits(github, "before", "after"), (actual) => actual === error);
});

test("flake updates read revisions from the lock file and accept unchanged output", async (t) => {
  const directory = fs.mkdtempSync(path.join(os.tmpdir(), "auto-update-test-"));
  const previous_directory = process.cwd();
  const previous_path = process.env.PATH;
  t.after(() => {
    process.chdir(previous_directory);
    process.env.PATH = previous_path;
    fs.rmSync(directory, {recursive: true, force: true});
  });
  const lock = (rev) => JSON.stringify({nodes: {nixpkgs: {locked: {rev}}}});
  fs.writeFileSync(path.join(directory, "flake.lock"), lock("before"));
  fs.writeFileSync(path.join(directory, "next.lock"), lock("after"));
  fs.writeFileSync(path.join(directory, "nix"), '#!/bin/sh\ncp next.lock flake.lock\n', {mode: 0o755});
  process.chdir(directory);
  process.env.PATH = `${directory}:${previous_path}`;
  assert.deepEqual(await update_flake(), [{sha: "before"}, {sha: "after"}]);
  assert.deepEqual(await update_flake(), [{sha: "after"}, {sha: "after"}]);
  fs.writeFileSync(path.join(directory, "nix"), '#!/bin/sh\necho "Nix failed" >&2\nexit 1\n');
  await assert.rejects(update_flake(), /Nix failed/);
});
