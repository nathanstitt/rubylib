require 'test/unit'
require 'inv/attribute_value'

class INV_Attribute_vale_test < Test::Unit::TestCase

    def test_attribute_value
	h = Hash.new
	h[ 'name'] = 'color' ;
	a1 = INV::Attribute.new ( h );

	
	a2 = INV::Attribute_Value.new( Hash['value','red','attribute',a1.db_pk ] )

	assert_equal( a2.attribute, a1.db_pk )
    end


end
