# Emacs Embedded

A small Emacs setup for embedded C and C++ development. It pairs the warm Ember theme with Eglot and clangd for navigation and diagnostics, Corfu for completion, and a project-root build command on `F5`.

## Getting started

Use Emacs 29 or later with `clangd` on `PATH`. Install the build tools your projects use, such as CMake and Ninja. Emacs installs Corfu through its package manager on the first launch.

Run the following command from this repository to try the configuration in a separate Emacs instance.

```sh
emacs --init-directory="$PWD"
```

For everyday use, keep `init.el` and `embedded.el` together in your Emacs init directory. Back up your previous `init.el` before replacing it. The startup file stores Customize settings in `custom.el`.

### Arch Linux

Install Emacs, clangd, CMake, and Ninja with `pacman`.

```sh
sudo pacman -S emacs clang cmake ninja
```

Install your cross-compiler and debug tools separately. Start Emacs from an environment where their `bin` directories are on `PATH` if you want to invoke them from Emacs.

## Keys

| Key | Action |
| --- | --- |
| `F5` or `C-c b` | Build from the project root and remember the command for this buffer |
| `C-u F5` | Edit the remembered build command |
| `F6` / `F7` | Go to the next / previous build diagnostic |
| `C-c d` | Jump to the definition |
| `C-c r` | Find references |
| `C-c SPC` | Request completion |
| `M-n` / `M-p` | Move through the Corfu suggestions |

## Cross-compiling with CMake and clangd

Set `EMACS_CLANGD_QUERY_DRIVER` in the environment that starts Emacs when clangd needs to query your cross-compiler for its system headers. The variable takes comma-separated compiler paths or globs. This example matches Arm GNU Toolchain installations under `/opt`.

```sh
export EMACS_CLANGD_QUERY_DRIVER='/opt/arm-gnu-toolchain-*/bin/arm-none-eabi-gcc,/opt/arm-gnu-toolchain-*/bin/arm-none-eabi-g++'
```

The compiler in the compilation database must match one of those paths. When the variable is unset, clangd starts with its usual compiler discovery. [clangd documentation on compiler queries](https://clangd.llvm.org/guides/system-headers#query-driver)

In the firmware project, enable `CMAKE_EXPORT_COMPILE_COMMANDS` when you configure the build, then point the project’s `.clangd` at the directory containing `compile_commands.json`. Run the following command from the firmware project root when using the PEVIRA `nucleo-f103rb` preset.

```sh
cmake --preset nucleo-f103rb -DCMAKE_EXPORT_COMPILE_COMMANDS=ON
```

Save this example as `.clangd` in the firmware project root.

```yaml
CompileFlags:
  CompilationDatabase: build/nucleo-f103rb
```

Use the directory for your active board preset. The database supplies project include paths, device macros, and CPU flags. [CMake documentation](https://cmake.org/cmake/help/latest/variable/CMAKE_EXPORT_COMPILE_COMMANDS.html) · [clangd configuration](https://clangd.llvm.org/config.html#compilationdatabase)

You can enter `cmake --build --preset nucleo-f103rb` at the `F5` prompt. To offer it as the project’s default, save the following in its `.dir-locals.el`.

```elisp
((nil . ((compile-command . "cmake --build --preset nucleo-f103rb"))))
```

## Credits

Pavel Pys, M.Sc. developed the original configuration. Pavel Pys and ChatGPT prepared this repository version and its documentation.
