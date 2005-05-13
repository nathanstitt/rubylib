require "rbconfig"
include Config


require "nas/spreadsheet/biffwriter"
require "nas/spreadsheet/olewriter"
require "nas/spreadsheet/workbook"
require "nas/spreadsheet/worksheet"
require "nas/spreadsheet/format"

module Spreadsheet
   class Excel < Workbook
      VERSION = "0.2.9"
   end
end
