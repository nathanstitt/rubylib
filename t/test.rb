#!/usr/bin/ruby -I/home/nas/code/allmedweb/lib -I/home/nas/code/allmedweb/ -C/home/nas/code/allmedweb

require 'db'

#require 'test/unit'
#require 'test/db'
#require 'test/db_row'
#require 'test/inv_item'
#require 'test/inv_attribute'
#require 'test/inv_attribute_value'
#require 'test/inv_sku'
#require 'test/inv_category'


uri = '/catalog.hms/edit/2'


f = uri[/\d+$/].to_i

isedit = 1 if uri =~ /edit/

s1 = "foo"
s2 = "foo"
puts ! ( s1 == s2 )
#puts isedit

__END__







#
