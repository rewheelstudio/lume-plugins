# lume-plugins

The official plugin repository of lume, a reader for e-ink devices. lume's store
shows what is merged here.

- `packages/`: the current package of each plugin (`.lume`) and the words and
  pictures the store shows about it (`.about`). `repo.json` says which the
  store features, which are made by lume, and which are blocked.
- `packages/lume.json`: the latest version of lume itself. Merging a new one offers
  it to every Kindle that has lume.
- `bin/lume-repo`: checks and signs packages. Built from lume's source by its CI.

A pull request shows what its packages may do. Merging it signs them, adds them
to [Releases](../../releases) and updates the store.

A device fetches a plugin's `.count` file once, the first time it installs the
plugin. GitHub's count of those downloads is the number of installs the store
shows; nothing else is collected.

Plugins by others are not taken yet, but anyone can run a repository of their
own.
