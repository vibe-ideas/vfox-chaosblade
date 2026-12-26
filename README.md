# vfox-chaosblade

[中文使用演示](https://vibe-ideas.github.io/vfox-chaosblade/#tour) · [Watch the 36-second walkthrough](https://vibe-ideas.github.io/vfox-chaosblade/en/#tour) · [Choose commands for your system](https://vibe-ideas.github.io/vfox-chaosblade/en/#install)

Install and switch [ChaosBlade](https://github.com/chaosblade-io/chaosblade) versions with [vfox](https://github.com/version-fox/vfox) or [mise](https://mise.jdx.dev/). The examples below select a version for the current project and check the executable with `blade version`.

## Requirements

- Use Linux or macOS on amd64 or arm64. Check the [upstream release assets](https://github.com/chaosblade-io/chaosblade/releases) for your OS and architecture. The plugin does not support Windows.
- macOS requires ChaosBlade 1.8.0 or later. These examples use 1.8.0 on macOS. On Linux, you can also use the [1.7.4 examples](https://vibe-ideas.github.io/vfox-chaosblade/en/?platform=linux#install).

## Use vfox

Run these commands from a new project in Bash with vfox 1.1.1.

```bash
vfox add chaosblade
vfox install chaosblade@1.8.0
eval "$(vfox activate bash)"
vfox use -p chaosblade@1.8.0
vfox exec chaosblade -- blade version
```

Use `vfox search chaosblade` to see other releases. To try the plugin directly from the main branch, replace the first command with the following.

```bash
vfox add --source https://github.com/vibe-ideas/vfox-chaosblade/archive/refs/heads/main.zip chaosblade
```

## Use mise

```bash
mise plugin install chaosblade https://github.com/vibe-ideas/vfox-chaosblade.git
mise use chaosblade@1.8.0
mise exec -- blade version
```

Use `mise ls-remote chaosblade` to list releases. To set a global default, use `mise use -g chaosblade@1.8.0` or `vfox use -g chaosblade@1.8.0` with your chosen manager.

## Environment

When activated, the plugin adds the installation directory to `PATH` and sets `CHAOSBLADE_HOME`. The walkthrough checks the installed CLI without running an experiment.

See the [site guide](website/README.md) to edit the translations or regenerate the video.
