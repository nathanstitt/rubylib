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


uri = '/catalog.hms/edit/0/2?foo'


f = uri.gsub!(/\?.*$/,'')

#md5 = Digest::MD5::new
#require "md5"

#f = uri[/(\d+)\/\d+$/].to_i

puts uri
puts f


__END__







#
