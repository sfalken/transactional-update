# SPDX-License-Identifier: GPL-2.0-or-later
# SPDX-FileCopyrightText: Copyright SUSE LLC

find_program(BATS bats)
find_program(ROOTLESSKIT rootlesskit)

if(BATS AND ROOTLESSKIT)
  add_test(NAME etc_changes
           COMMAND ${BATS} --tap --output ${CMAKE_CURRENT_BINARY_DIR}
                   ${CMAKE_CURRENT_SOURCE_DIR}/etc_changes.bats)
  set_tests_properties(etc_changes PROPERTIES
    ENVIRONMENT "TOTEST=$<TARGET_FILE:transactional-update-sync-etc-state>")
else()
  message(WARNING "To run tests please install bats and rootlesskit.")
endif()
