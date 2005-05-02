#!/usr/bin/ruby


require 'nas/inv/pricelist_report'

pdf=NAS::INV::PricelistReport.new


bad=pdf.bad_category_items
if ! bad.empty?
    puts "The following items are in a category with less than 10 items in it.\nTherefore, the category almost certainly is incorrect."
    bad.each{ | b | 
	$stderr.puts sprintf("%-20s%s",b.first,b.last)
    }
end

if File.exists? pdf.filename
    $stderr.puts "#{pdf.filename} exists, and I'm cowardly refusing to overwrite it.\nPlease move it away."
else
#    pdf.save
end






