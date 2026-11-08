# SPDX-License-Identifier: GPL-2.0-or-later
# SPDX-FileCopyrightText: Copyright SUSE LLC

if(TU_BUILD_DOC)
  set(api_xmls
    ${CMAKE_CURRENT_BINARY_DIR}/tukit-org.opensuse.tukit.Snapshot.xml
    ${CMAKE_CURRENT_BINARY_DIR}/tukit-org.opensuse.tukit.Transaction.xml)
  foreach(iface Snapshot Transaction)
    add_custom_command(
      OUTPUT ${CMAKE_CURRENT_BINARY_DIR}/tukit-org.opensuse.tukit.${iface}.xml
      COMMAND ${XSLTPROC_EXECUTABLE} -o ${CMAKE_CURRENT_BINARY_DIR}/tukit-org.opensuse.tukit.${iface}.xml
              ${CMAKE_CURRENT_SOURCE_DIR}/spec-to-docbook.xsl
              ${CMAKE_SOURCE_DIR}/dbus/org.opensuse.tukit.${iface}.xml
      DEPENDS spec-to-docbook.xsl ${CMAKE_SOURCE_DIR}/dbus/org.opensuse.tukit.${iface}.xml
      VERBATIM)
  endforeach()

  add_custom_command(
    OUTPUT transactional-update.txt
    COMMAND ${XMLLINT_EXECUTABLE} --nonet --xinclude --postvalid --noent --noout
            ${CMAKE_CURRENT_SOURCE_DIR}/transactional-update.xml
    COMMAND ${CMAKE_COMMAND}
            -DXSLTPROC=${XSLTPROC_EXECUTABLE} -DBROWSER=${TU_BROWSER}
            "-DBROWSER_ARGS=${TU_BROWSER_ARGS}"
            -DINPUT=${CMAKE_CURRENT_SOURCE_DIR}/transactional-update.xml
            -DOUTPUT=${CMAKE_CURRENT_BINARY_DIR}/transactional-update.txt
            -P ${CMAKE_CURRENT_SOURCE_DIR}/MakeTxt.cmake
    DEPENDS transactional-update.xml
    VERBATIM)

  # gtk-doc HTML output, generated in the build directory
  add_custom_command(
    OUTPUT html/index.html
    COMMAND ${CMAKE_COMMAND} -E make_directory html
    COMMAND ${GTKDOC_MKHTML_EXECUTABLE} tukit ${CMAKE_CURRENT_SOURCE_DIR}/transactional-update-docs.xml
    WORKING_DIRECTORY ${CMAKE_CURRENT_BINARY_DIR}/html
    DEPENDS transactional-update-docs.xml transactional-update.xml ${api_xmls}
            ${CMAKE_SOURCE_DIR}/man/transactional-update.8.xml
            ${CMAKE_SOURCE_DIR}/man/transactional-update.conf.5.xml
            ${CMAKE_SOURCE_DIR}/man/tukit.conf.5.xml
    VERBATIM)

  add_custom_target(doc ALL DEPENDS transactional-update.txt html/index.html)

  install(FILES ${CMAKE_CURRENT_BINARY_DIR}/transactional-update.txt
          DESTINATION "${CMAKE_INSTALL_DOCDIR}")
  install(DIRECTORY ${CMAKE_CURRENT_BINARY_DIR}/html/
          DESTINATION "${CMAKE_INSTALL_DOCDIR}/html"
          FILES_MATCHING PATTERN "*.html" PATTERN "*.css" PATTERN "*.png" PATTERN "*.devhelp2")
  install(DIRECTORY html/png/ DESTINATION "${CMAKE_INSTALL_DOCDIR}/html/png")
endif()
