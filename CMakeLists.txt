# SPDX-License-Identifier: GPL-2.0-or-later
# SPDX-FileCopyrightText: Copyright SUSE LLC

cmake_minimum_required(VERSION 3.16...4.0)

# Semantic versioning, increase major version on incompatible interface change
project(transactional-update VERSION 6.1.3 LANGUAGES C CXX)

# Libtool-style library versioning, kept for ABI compatibility with the
# former autotools build (libtukit.so.<CURRENT-AGE>.<AGE>.<REVISION>).
# Increase on any interface change and reset revision
set(LIBTOOL_CURRENT 9)
# On interface change increase if backwards compatible, reset otherwise
set(LIBTOOL_AGE 1)
# Increase on *any* C/C++ library code change, reset at interface change
set(LIBTOOL_REVISION 3)
math(EXPR TUKIT_SOVERSION "${LIBTOOL_CURRENT} - ${LIBTOOL_AGE}")
set(TUKIT_LIB_VERSION "${TUKIT_SOVERSION}.${LIBTOOL_AGE}.${LIBTOOL_REVISION}")

set(PACKAGE "${PROJECT_NAME}")
set(VERSION "${PROJECT_VERSION}")

if(CMAKE_INSTALL_PREFIX_INITIALIZED_TO_DEFAULT)
  set(CMAKE_INSTALL_PREFIX "/usr" CACHE PATH "Install path prefix" FORCE)
endif()

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_C_STANDARD 11)

include(GNUInstallDirs)
include(FindPkgConfig)
include(CTest)

# The configuration directory is installed relative to the prefix
# (${prefix}${sysconfdir}, e.g. /usr/etc) and also looked up in the
# system-wide location (e.g. /etc).
set(TU_SYSCONFDIR "/etc" CACHE PATH "System configuration directory (absolute path)")

option(ENABLE_DOC "Build man pages and documentation (if the tools are available)" ON)
option(WITH_DOC "Require building man pages and documentation" OFF)

# --- Dependencies -----------------------------------------------------------

pkg_check_modules(ECONF REQUIRED IMPORTED_TARGET libeconf)
pkg_check_modules(SELINUX REQUIRED IMPORTED_TARGET libselinux)
pkg_check_modules(LIBMOUNT REQUIRED IMPORTED_TARGET mount)
pkg_check_modules(LIBRPM REQUIRED IMPORTED_TARGET rpm)
pkg_check_modules(LIBSYSTEMD REQUIRED IMPORTED_TARGET libsystemd)
find_package(Threads REQUIRED)

if(LIBRPM_VERSION VERSION_GREATER_EQUAL "4.15")
  set(HAVE_RPMDBCOOKIE 1)
endif()

function(tu_pkg_var out pkg var)
  pkg_get_variable(_val ${pkg} ${var})
  if(NOT _val)
    message(FATAL_ERROR "Could not determine value for '${var}' - is the '${pkg}.pc' file installed?")
  endif()
  set(${out} "${_val}" PARENT_SCOPE)
endfunction()

tu_pkg_var(SYSTEMDDIR systemd systemdsystemunitdir)
tu_pkg_var(TMPFILESDIR systemd tmpfilesdir)
tu_pkg_var(DRACUTDIR dracut dracutmodulesdir)
tu_pkg_var(UDEVDIR udev udevdir)
tu_pkg_var(DBUSDATADIR dbus-1 datadir)
tu_pkg_var(DBUSINTERFACESDIR dbus-1 interfaces_dir)
tu_pkg_var(DBUSSYSTEMBUSSERVICEDIR dbus-1 system_bus_services_dir)

set(DBUSCONFDIR "${DBUSDATADIR}/dbus-1/system.d")
set(LOGROTATEDDIR "${TU_SYSCONFDIR}/logrotate.d")

# Honour DESTDIR-less staging: the directories above are absolute paths
# reported by the system; installing into them is up to the packager's
# DESTDIR / the *_DIR cache overrides below.
foreach(v SYSTEMDDIR DRACUTDIR DBUSCONFDIR DBUSINTERFACESDIR
          DBUSSYSTEMBUSSERVICEDIR LOGROTATEDDIR)
  set(${v} "${${v}}" CACHE PATH "Install directory (${v})")
endforeach()

# --- Documentation tools ----------------------------------------------------

set(TU_BUILD_MAN OFF)
set(TU_BUILD_DOC OFF)
if(ENABLE_DOC OR WITH_DOC)
  set(_doc_missing "")
  find_program(XSLTPROC_EXECUTABLE xsltproc)
  if(NOT XSLTPROC_EXECUTABLE)
    list(APPEND _doc_missing xsltproc)
  endif()
  find_program(XMLLINT_EXECUTABLE xmllint)
  find_program(XMLCATALOG_EXECUTABLE xmlcatalog)

  # DocBook DTD and stylesheets in the local XML catalog
  set(_catalog "/etc/xml/catalog")
  foreach(_entry "-//OASIS//DTD DocBook XML V4.3//EN"
                 "http://docbook.sourceforge.net/release/xsl/current/manpages/docbook.xsl")
    if(XMLCATALOG_EXECUTABLE AND EXISTS "${_catalog}")
      execute_process(COMMAND ${XMLCATALOG_EXECUTABLE} ${_catalog} "${_entry}"
                      RESULT_VARIABLE _rc OUTPUT_QUIET ERROR_QUIET)
      if(NOT _rc EQUAL 0)
        list(APPEND _doc_missing "XML catalog entry ${_entry}")
      endif()
    else()
      list(APPEND _doc_missing "XML catalog (${_entry})")
    endif()
  endforeach()

  if(NOT _doc_missing)
    set(TU_BUILD_MAN ON)
  endif()

  # Full documentation (text + HTML) needs more tools
  find_program(TU_BROWSER w3m)
  if(TU_BROWSER)
    set(TU_BROWSER_ARGS "-T text/html -dump")
  else()
    find_program(TU_BROWSER elinks)
    set(TU_BROWSER_ARGS "-no-numbering -no-references -dump")
  endif()
  if(NOT TU_BROWSER)
    list(APPEND _doc_missing "w3m or elinks")
  endif()
  find_program(GTKDOC_MKHTML_EXECUTABLE gtkdoc-mkhtml)
  if(NOT GTKDOC_MKHTML_EXECUTABLE)
    list(APPEND _doc_missing gtkdoc-mkhtml)
  endif()
  if(NOT XMLLINT_EXECUTABLE)
    list(APPEND _doc_missing xmllint)
  endif()
  find_package(Python3 COMPONENTS Interpreter)
  if(Python3_FOUND)
    execute_process(COMMAND ${Python3_EXECUTABLE} -c "import lxml"
                    RESULT_VARIABLE _rc OUTPUT_QUIET ERROR_QUIET)
    if(NOT _rc EQUAL 0)
      list(APPEND _doc_missing "python lxml")
    endif()
  else()
    list(APPEND _doc_missing python3)
  endif()

  if(NOT _doc_missing)
    set(TU_BUILD_DOC ON)
  elseif(WITH_DOC)
    list(JOIN _doc_missing ", " _m)
    message(FATAL_ERROR "missing dependencies for building documentation: ${_m}")
  else()
    list(JOIN _doc_missing ", " _m)
    message(WARNING "not building all man pages and documentation (missing: ${_m})")
  endif()
endif()

# --- Configure-time substitutions -------------------------------------------

set(prefix "${CMAKE_INSTALL_PREFIX}")
set(exec_prefix "${CMAKE_INSTALL_PREFIX}")
set(libdir "${CMAKE_INSTALL_FULL_LIBDIR}")
set(includedir "${CMAKE_INSTALL_FULL_INCLUDEDIR}")
set(sbindir "${CMAKE_INSTALL_FULL_SBINDIR}")
set(libexecdir "${CMAKE_INSTALL_FULL_LIBEXECDIR}")
set(sysconfdir "${TU_SYSCONFDIR}")

configure_file(config.h.in config.h)
configure_file(tukit.pc.in tukit.pc @ONLY)

add_compile_definitions(PACKAGE="${PACKAGE}" VERSION="${VERSION}")
include_directories(${CMAKE_CURRENT_BINARY_DIR})

add_subdirectory(lib)
add_subdirectory(tukit)
add_subdirectory(dbus)
add_subdirectory(sbin)
add_subdirectory(man)
add_subdirectory(systemd)
add_subdirectory(logrotate)
add_subdirectory(dracut)
add_subdirectory(snapper)
add_subdirectory(doc)
add_subdirectory(etc)
add_subdirectory(tests)

install(FILES "${CMAKE_CURRENT_BINARY_DIR}/tukit.pc"
        DESTINATION "${CMAKE_INSTALL_LIBDIR}/pkgconfig")
