# SPDX-License-Identifier: GPL-2.0-or-later
# SPDX-FileCopyrightText: Copyright SUSE LLC

set(DRACUT_MODULE_DIR "${DRACUTDIR}/50transactional-update")

add_executable(transactional-update-sync-etc-state sync-etc-state.cpp)

install(TARGETS transactional-update-sync-etc-state
        RUNTIME DESTINATION "${CMAKE_INSTALL_LIBEXECDIR}")
install(PROGRAMS module-setup.sh transactional-update-sync-etc-state.sh
        DESTINATION "${DRACUT_MODULE_DIR}")
install(FILES transactional-update-sync-etc-state.service
        DESTINATION "${DRACUT_MODULE_DIR}")
