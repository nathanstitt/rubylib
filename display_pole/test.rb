#!/usr/bin/ruby


require 'logic_controls'




lc=LogicControlsDisplay.new('/dev/ttyS0')


sub=1586.45
tax=45.43
total=456789.36


lc.line_one=sprintf("%-#{LogicControlsDisplay::LINE_LENGTH}s",'foofdsj akfadsjl fdas fadsjl fasld fjlkasd')
lc.line_two=sprintf('%-s%11.2f', '0838BKSM',total)

