#!/usr/bin/ruby


require 'test/unit'
require 'nas/user/role'
require 'nas/customer'

require 'nas/address'

class Role_test < Test::Unit::TestCase






    def test_parse
	str='Altoona, IA 50009'
	res = NAS::Address.ParseLastLine( str )
	puts res.zip
	assert_not_nil( res.zip )
	assert_not_nil( res.city )
	assert_not_nil( res.state )
	assert_equal( true, res.success? )
    end

end




if __FILE__ == $0

end
