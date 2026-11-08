# SPDX-License-Identifier: GPL-2.0-or-later
# SPDX-FileCopyrightText: Copyright SUSE LLC

if(TU_BUILD_MAN)
  set(man_xslt_args
    --nonet --xinclude
    --stringparam sysconfdir ${TU_SYSCONFDIR}
    --stringparam prefix ${CMAKE_INSTALL_PREFIX}
    --path ${CMAKE_CURRENT_SOURCE_DIR}
    ${CMAKE_CURRENT_SOURCE_DIR}/custom-man.xsl)

  # transactional-update.8 also produces the .service.8 and .timer.8 pages
  add_custom_command(
    OUTPUT transactional-update.8 transactional-update.service.8 transactional-update.timer.8
    COMMAND ${XSLTPROC_EXECUTABLE} -o ${CMAKE_CURRENT_BINARY_DIR}/transactional-update.8
            ${man_xslt_args} ${CMAKE_CURRENT_SOURCE_DIR}/transactional-update.8.xml
    DEPENDS transactional-update.8.xml custom-man.xsl
    WORKING_DIRECTORY ${CMAKE_CURRENT_BINARY_DIR}
    VERBATIM)
  add_custom_command(
    OUTPUT transactional-update.conf.5
    COMMAND ${XSLTPROC_EXECUTABLE} -o ${CMAKE_CURRENT_BINARY_DIR}/transactional-update.conf.5
            ${man_xslt_args} ${CMAKE_CURRENT_SOURCE_DIR}/transactional-update.conf.5.xml
    DEPENDS transactional-update.conf.5.xml custom-man.xsl
    VERBATIM)
  add_custom_command(
    OUTPUT tukit.conf.5
    COMMAND ${XSLTPROC_EXECUTABLE} -o ${CMAKE_CURRENT_BINARY_DIR}/tukit.conf.5
            ${man_xslt_args} ${CMAKE_CURRENT_SOURCE_DIR}/tukit.conf.5.xml
    DEPENDS tukit.conf.5.xml custom-man.xsl
    VERBATIM)

  add_custom_target(man ALL DEPENDS
    transactional-update.8 transactional-update.service.8 transactional-update.timer.8
    transactional-update.conf.5 tukit.conf.5)

  install(FILES
    ${CMAKE_CURRENT_BINARY_DIR}/transactional-update.8
    ${CMAKE_CURRENT_BINARY_DIR}/transactional-update.service.8
    ${CMAKE_CURRENT_BINARY_DIR}/transactional-update.timer.8
    DESTINATION "${CMAKE_INSTALL_MANDIR}/man8")
  install(FILES
    ${CMAKE_CURRENT_BINARY_DIR}/transactional-update.conf.5
    ${CMAKE_CURRENT_BINARY_DIR}/tukit.conf.5
    DESTINATION "${CMAKE_INSTALL_MANDIR}/man5")
endif()
