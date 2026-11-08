# SPDX-License-Identifier: GPL-2.0-or-later
# SPDX-FileCopyrightText: Copyright SUSE LLC

add_library(tukit SHARED
  Transaction.cpp
  SnapshotManager.cpp
  Snapshot/Snapper.cpp
  Snapshot/Podman.cpp
  Mount.cpp
  Reboot.cpp
  Configuration.cpp
  Util.cpp
  Supplement.cpp
  Plugins.cpp
  Bindings/CBindings.cpp
  BlsEntry.cpp
)

target_compile_definitions(tukit PRIVATE
  PREFIX="${CMAKE_INSTALL_PREFIX}"
  CONFDIR="${TU_SYSCONFDIR}")
target_link_libraries(tukit PRIVATE PkgConfig::ECONF PkgConfig::LIBMOUNT PkgConfig::SELINUX)
set_target_properties(tukit PROPERTIES
  VERSION ${TUKIT_LIB_VERSION}
  SOVERSION ${TUKIT_SOVERSION})
target_include_directories(tukit PUBLIC
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}>)

install(TARGETS tukit LIBRARY DESTINATION "${CMAKE_INSTALL_LIBDIR}")
install(FILES
  Transaction.hpp
  SnapshotManager.hpp
  Reboot.hpp
  Bindings/libtukit.h
  DESTINATION "${CMAKE_INSTALL_INCLUDEDIR}/tukit")
