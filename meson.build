project('xway48', 'c',
  version : '0.1.0',
  license : 'GPL-2.0-or-later',
  default_options : [
    'c_std=gnu11',
    'warning_level=2',
  ],
)

cc = meson.get_compiler('c')

# Optional readline for interactive CLI Saturn debugger
readline_dep = cc.find_library('readline', required : false)
have_readline = readline_dep.found() and cc.has_header('readline/readline.h')

# Generate clean config.h in Meson build directory (never touches legacy root config.h)
conf = configuration_data()
conf.set('VERSION_MAJOR', 0)
conf.set('VERSION_MINOR', 1)
conf.set('PATCHLEVEL', 0)
conf.set('COMPILE_VERSION', 1)
conf.set_quoted('COMPILE_TIME', '2026-11-28')
conf.set_quoted('COMPILE_BY', 'Sergio Melas')
conf.set('HAVE_STDINT_H', 1)
conf.set('HAVE_UNISTD_H', 1)
conf.set('HAVE_FCNTL_H', 1)
conf.set('HAVE_TERMIOS_H', 1)
conf.set('HAVE_SYS_TIME_H', 1)
conf.set('HAVE_SYS_IOCTL_H', 1)
conf.set('HAVE_STRING_H', 1)
conf.set('HAVE_STDLIB_H', 1)
conf.set('HAVE_MEMORY_H', 1)
conf.set('HAVE_GETTIMEOFDAY', 1)
conf.set('HAVE_STRDUP', 1)
conf.set('HAVE_STRRCHR', 1)
conf.set('HAVE_MEMSET', 1)
conf.set('HAVE_MKDIR', 1)
conf.set('HAVE_SELECT', 1)
conf.set('HAVE_UNAME', 1)
if have_readline
  conf.set('HAVE_READLINE', 1)
  conf.set('HAVE_READLINE_READLINE_H', 1)
  conf.set('HAVE_READLINE_HISTORY_H', 1)
endif

configure_file(output : 'config.h', configuration : conf)

# Strict Zone 1 / Zone 2 include directories (ZERO X11/GTK/Wayland paths in Core)
inc_core = include_directories('src', 'src/core', 'hal/Interfaces')

# Keep legacy x48 core warning-clean while preserving strict error checks
core_c_args = [
  '-Wno-unused-parameter',
  '-Wno-sign-compare',
  '-Wno-implicit-fallthrough',
  '-Wno-unused-but-set-variable',
  '-Wno-unused-function',
]

# ==============================================================================
# ZONE 1: 100% Display- & OS-Agnostic HP 48 Saturn Emulator Core (libx48core.a)
# ==============================================================================
core_sources = files(
  'src/actions.c',
  'src/debugger.c',
  'src/device.c',
  'src/disasm.c',
  'src/emulate.c',
  'src/errors.c',
  'src/init.c',
  'src/memory.c',
  'src/register.c',
  'src/romio.c',
  'src/rpl.c',
  'src/serial.c',
  'src/timer.c',
  'src/core/lcd_core.c',
  'src/core/cli_options.c',
  'src/core/core_input.c',
)

core_deps = []
if have_readline
  core_deps += readline_dep
endif

libx48core = static_library('x48core',
  core_sources,
  include_directories : inc_core,
  c_args : core_c_args,
  dependencies : core_deps,
)

# ==============================================================================
# ZONE 3: Native Wayland Frontend (GTK3 + Cairo — M1 / v0.2.0)
# ==============================================================================
gtk3_dep = dependency('gtk+-3.0')
cairo_dep = dependency('cairo')
pangocairo_dep = dependency('pangocairo')
m_dep = cc.find_library('m', required : false)

frontend_sources = files(
  'src/main_xway48.c',
  'src/frontend/gtk3/frontend_gtk3.c',
)

executable('xway48',
  frontend_sources,
  include_directories : inc_core,
  link_with : libx48core,
  dependencies : core_deps + [gtk3_dep, cairo_dep, pangocairo_dep, m_dep],
  install : true,
)

# ==============================================================================
# Standalone HP 48 CLI Utilities (100% X11-Free)
# ==============================================================================
executable('dump2rom',
  'src/dump2rom.c',
  include_directories : inc_core,
  c_args : core_c_args,
  install : true,
)

executable('mkcard',
  'src/mkcard.c',
  include_directories : inc_core,
  c_args : core_c_args,
  install : true,
)

executable('checkrom',
  ['src/checkrom.c', 'src/romio.c'],
  include_directories : inc_core,
  c_args : core_c_args,
  install : true,
)
