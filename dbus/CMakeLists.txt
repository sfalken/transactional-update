# SPDX-License-Identifier: GPL-2.0-or-later
# SPDX-FileCopyrightText: Copyright SUSE LLC

add_executable(tukitd tukitd.c)
target_include_directories(tukitd PRIVATE ${CMAKE_SOURCE_DIR}/lib)
target_link_libraries(tukitd PRIVATE tukit PkgConfig::LIBSYSTEMD Threads::Threads)

install(TARGETS tukitd RUNTIME DESTINATION "${CMAKE_INSTALL_SBINDIR}")
install(FILES org.opensuse.tukit.conf DESTINATION "${DBUSCONFDIR}")
install(FILES org.opensuse.tukit.service DESTINATION "${DBUSSYSTEMBUSSERVICEDIR}")
install(FILES org.opensuse.tukit.Transaction.xml org.opensuse.tukit.Snapshot.xml
        DESTINATION "${DBUSINTERFACESDIR}")
install(FILES tukitd.service DESTINATION "${SYSTEMDDIR}")
