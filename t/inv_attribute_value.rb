require 'test/unit'
require 'nas/inv/attribute_value'

class INV_AttributeValue_test < Test::Unit::TestCase

    def teardown
	NAS::DB.instance.exec('delete from attribute');
	NAS::DB.instance.exec('delete from attribute_value');
    end

    def test_attribute_value
	h = Hash[ 'name', 'Sizer','type_id',NAS::DEF::ATTR_MULTI_CHOICE ]
	a1 = NAS::INV::Attribute.find( h );

	a2 = NAS::INV::AttributeValue.new( Hash['value','red','attribute_id',a1.db_pk ] )

	assert_equal( a2.attribute_id, a1.db_pk )
    end


end
