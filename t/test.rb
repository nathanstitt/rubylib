#!/usr/bin/ruby -I/home/nas/code/allmedweb/lib -I/home/nas/code/allmedweb/ -C/home/nas/code/allmedweb

require 'db'
require 'defaults'



#require 'test/unit'
#require 'test/db'
#require 'test/db_row'
#require 'test/inv_item'
#require 'test/inv_attribute'
#require 'test/inv_attribute_value'
#require 'test/inv_sku'
#require 'test/inv_category'

#require 'test/webfile.rb'




class Foo
    FFF = Hash[ \
	'Home' => '/index.hms', \
	'Catalog' => '/catalog.hms' ]
	
end

class Tem < Foo
    FFF = Foo::FFF

    
end

puts Tem::FFF.keys

__END__





io = open("/home/nas/code/allmedweb/www/css/main.css", "r")
puts io.type
im = ImageSize.new ( io.read )

puts im.get_type.type


temp_name = ( rand(99999999) + 100 ).to_s
puts temp_name

temp_name = temp_name.slice!(0..1) + '/' + temp_name
puts   temp_name 

file = "foogif"

ext = file[/\.(\w+)$/].to_s

puts ext
#
