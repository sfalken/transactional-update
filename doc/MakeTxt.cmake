# SPDX-License-Identifier: GPL-2.0-or-later
# SPDX-FileCopyrightText: Copyright SUSE LLC
#
# Helper: render DocBook to HTML with xsltproc and dump it as text.

separate_arguments(_browser_args UNIX_COMMAND "${BROWSER_ARGS}")
execute_process(
  COMMAND ${XSLTPROC} --stringparam generate.toc "book toc"
          --stringparam section.autolabel 1
          --stringparam section.label.includes.component.label 1
          --stringparam toc.max.depth 3 --xinclude --nonet
          http://docbook.sourceforge.net/release/xsl/current/html/docbook.xsl ${INPUT}
  COMMAND ${BROWSER} ${_browser_args}
  OUTPUT_FILE ${OUTPUT}
  RESULT_VARIABLE _rc)
if(NOT _rc EQUAL 0)
  message(FATAL_ERROR "Generating ${OUTPUT} failed")
endif()
