#!/usr/bin/ruby -I/home/nas/code/allmedweb/lib -I/home/nas/code/allmedweb/ -C/home/nas/code/allmedweb

require 'db'

require 'test/unit'
require 'test/db'
require 'test/db_row'
require 'test/inv_item'
require 'test/inv_attribute'
require 'test/inv_attribute_value'
require 'test/inv_sku'
require 'test/inv_category'




class Foo
    def test
#	puts 'Foo::test'
    end

    def destroy
#	self = nil
    end
end

f = Foo.new
f.test
f.destroy
f.test


__END__







#
