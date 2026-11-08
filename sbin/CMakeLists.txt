# SPDX-License-Identifier: GPL-2.0-or-later
# SPDX-FileCopyrightText: Copyright SUSE LLC

add_executable(create_dirs_from_rpmdb create_dirs_from_rpmdb.c)
target_link_libraries(create_dirs_from_rpmdb PRIVATE PkgConfig::LIBRPM PkgConfig::SELINUX)

configure_file(transactional-update.in transactional-update @ONLY
               FILE_PERMISSIONS OWNER_READ OWNER_WRITE OWNER_EXECUTE
                                GROUP_READ GROUP_EXECUTE WORLD_READ WORLD_EXECUTE)

install(TARGETS create_dirs_from_rpmdb RUNTIME DESTINATION "${CMAKE_INSTALL_SBINDIR}")
install(PROGRAMS "${CMAKE_CURRENT_BINARY_DIR}/transactional-update"
        DESTINATION "${CMAKE_INSTALL_SBINDIR}")
