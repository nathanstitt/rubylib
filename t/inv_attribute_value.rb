require 'test/unit'
require 'inv/attribute_value'

class INV_AttributeValue_test < Test::Unit::TestCase

    def teardown
	DB.instance.exec('delete from attribute');
	DB.instance.exec('delete from attribute_value');
    end

    def test_attribute_value
	h = Hash[ 'name', 'Sizer','type_id',DEF::ATTR_MULTI_CHOICE ]
	a1 = INV::Attribute.find ( h );

	a2 = INV::AttributeValue.new( Hash['value','red','attribute_id',a1.db_pk ] )

	assert_equal( a2.attribute_id, a1.db_pk )
    end


end
