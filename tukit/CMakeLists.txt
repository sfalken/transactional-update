# SPDX-License-Identifier: GPL-2.0-or-later
# SPDX-FileCopyrightText: Copyright SUSE LLC

add_executable(tukit-cli main.cpp tukit.cpp)
set_target_properties(tukit-cli PROPERTIES OUTPUT_NAME tukit)
target_include_directories(tukit-cli PRIVATE ${CMAKE_SOURCE_DIR}/lib)
target_link_libraries(tukit-cli PRIVATE tukit PkgConfig::ECONF PkgConfig::LIBMOUNT)

install(TARGETS tukit-cli RUNTIME DESTINATION "${CMAKE_INSTALL_SBINDIR}")
