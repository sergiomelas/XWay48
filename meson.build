project('xway48', 'c', 'vala',
  version : run_command('awk', '-F=', '/^Version=/{gsub(/[[:space:]]/, "", $2); print $2; exit}', 'VERSION', check : true).stdout().strip(),
  license : 'GPL-3.0-or-later',
  default_options : [
    'c_std=gnu11',
    'warning_level=2',
  ],
)

fs = import('fs')
_version_file_dep = fs.read('VERSION')
_ver_parts = meson.project_version().split('.')

cc = meson.get_compiler('c')

# Optional readline for interactive CLI Saturn debugger
readline_dep = cc.find_library('readline', required : false)
have_readline = readline_dep.found() and cc.has_header('readline/readline.h')

# Generate clean config.h in Meson build directory (never touches legacy root config.h)
conf = configuration_data()
conf.set('VERSION_MAJOR', _ver_parts[0].to_int())
conf.set('VERSION_MINOR', _ver_parts[1].to_int())
conf.set('PATCHLEVEL', _ver_parts[2].to_int())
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
  'src/timer.c',
  'src/core/lcd_core.c',
  'src/core/cli_options.c',
  'src/core/core_input.c',
  'src/core/config_paths.c',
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
# ZONE 3: Native Wayland Frontend (GTK3 + Cairo + Linux Audio — M3 / v0.0.1)
# ==============================================================================
gtk3_dep = dependency('gtk+-3.0')
cairo_dep = dependency('cairo')
pangocairo_dep = dependency('pangocairo')
pulse_dep = dependency('libpulse-simple', required : false)
threads_dep = dependency('threads')
m_dep = cc.find_library('m', required : false)

inc_fe = include_directories('src', 'src/core', 'hal/Interfaces', 'src/frontend/gtk3')

embedded_langs = get_option('embedded_langs')
fe_c_args = [
  '-DXWAY48_EMBEDDED_LANGS="' + embedded_langs + '"',
  '-Wno-unused-variable',
  '-Wno-unused-but-set-variable',
  '-Wno-unused-function',
  '-Wno-unused-parameter',
  '-Wno-discarded-qualifiers',
  '-Wno-incompatible-pointer-types',
  '-Wno-cast-function-type',
  '-Wno-pointer-sign',
  '-Wno-sign-compare',
]
fe_deps = core_deps + [gtk3_dep, cairo_dep, pangocairo_dep, threads_dep, m_dep]
if pulse_dep.found()
  fe_c_args += '-DHAVE_PULSE_SIMPLE=1'
  fe_deps += pulse_dep
endif

gnome = import('gnome')
if embedded_langs != ''
  xway48_resources = gnome.compile_resources('xway48-resources',
    meson.current_build_dir() / 'xway48.gresource.xml',
    source_dir : ['Documentation', '.', meson.current_build_dir()],
  )
else
  xway48_resources = gnome.compile_resources('xway48-resources',
    'data/xway48.gresource.xml',
    source_dir : ['Documentation', '.'],
  )
endif

frontend_sources = [
  files(
    'src/main_xway48.c',
    'src/frontend/gtk3/x48_faceplate_data.c',
    'src/frontend/gtk3/x48_i18n.c',
    'src/frontend/gtk3/Settings.vala',
    'src/frontend/gtk3/RomManager.vala',
    'src/frontend/gtk3/AboutDialog.vala',
    'src/frontend/gtk3/PreferencesDialog.vala',
    'src/frontend/gtk3/UserGuide.vala',
    'src/frontend/gtk3/EasterEgg.vala',
    'src/frontend/gtk3/FaceplateView.vala',
    'src/frontend/gtk3/XWay48Frontend.vala',
    'src/frontend/gtk3/vapi/x48_hal.vapi',
    'hal/Linux/audio_linux.c',
    'hal/Linux/serial_linux.c',
    'hal/Linux/runtime_linux.c',
  ),
  xway48_resources,
]

executable('xway48',
  frontend_sources,
  include_directories : inc_fe,
  c_args : fe_c_args,
  vala_args : ['--pkg=gtk+-3.0', '--pkg=cairo', '--pkg=pangocairo'],
  link_with : libx48core,
  dependencies : fe_deps,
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
