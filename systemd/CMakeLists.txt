# SPDX-License-Identifier: GPL-2.0-or-later
# SPDX-FileCopyrightText: Copyright SUSE LLC

foreach(unit transactional-update.service transactional-update-cleanup.service
             prepare-nextroot-for-softreboot.service)
  configure_file(${unit}.in ${unit} @ONLY)
  install(FILES "${CMAKE_CURRENT_BINARY_DIR}/${unit}" DESTINATION "${SYSTEMDDIR}")
endforeach()

install(FILES
  transactional-update.timer
  transactional-update-cleanup.timer
  create-dirs-from-rpmdb.service
  DESTINATION "${SYSTEMDDIR}")
install(PROGRAMS prepare-nextroot-for-softreboot DESTINATION "${CMAKE_INSTALL_LIBEXECDIR}")
