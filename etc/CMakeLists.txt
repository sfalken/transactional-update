# SPDX-License-Identifier: GPL-2.0-or-later
# SPDX-FileCopyrightText: Copyright SUSE LLC

install(FILES transactional-update.conf tukit.conf
        DESTINATION "${CMAKE_INSTALL_PREFIX}${TU_SYSCONFDIR}")
