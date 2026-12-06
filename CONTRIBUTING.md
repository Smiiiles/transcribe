# Contributing

Thanks for wanting to help. Bug reports, ideas and pull requests are all welcome.

## Reporting a bug

Open an [issue](https://github.com/Smiiiles/transcribe/issues). Describe what you did, what you expected and what happened instead. Also say which OS, GPU and mode (server, client or `--local`) you use, and include the full terminal output of the failing command. Leave out paths, IPs, keys or anything else you don't want public.

## Making a change

1. Fork the repo and branch off `main`.
2. Run `transcribe` on a short test file in the modes your change touches (server, client, `--local`), on Linux and, if you can, macOS or Windows.
3. Run the same check as CI:

   ~~~
   shellcheck -S error -e SC2148 transcribe install.sh
   ~~~

4. If users will notice the change, add a line under `[Unreleased]` in [CHANGELOG.md](CHANGELOG.md).
5. Open a pull request that says what changed and how you tested it.

Open an issue first for bigger changes or new features, so we can agree on the approach before you spend time on it.

## Be careful with

- the installers: what they download and from where. People pipe them straight into a shell, so a changed URL runs someone else's code on their machine
- cleanup in the shared folder. It's often a share used for other files too, so a wrong delete hits more than transcribe's own files

Say in the pull request if your change touches any of these, and why.

## License

By contributing, you agree that your contributions are licensed under the MIT License, the same as the rest of the project.

If you contribute code or text you didn't write, say where it's from and make sure its license allows it.
