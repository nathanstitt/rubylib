require 'test/unit'
require 'inv/item_attribute'

class INV_Item_Attribute_test < Test::Unit::TestCase

    def setup
	DB.instance.exec('delete from attribute');
	DB.instance.exec("select setval('attribute_seq',1)");
    end

    def teardown
	DB.instance.exec('delete from attribute');
	DB.instance.exec("select setval('attribute_seq',1)");
    end

    def test_newattrib
	h = Hash.new
	h[ 'name'] = 'color' ;
	a = INV::Attribute.new ( h );
	assert_equal( a.name, 'color' )

	
    end

    def test_newattrib_id
	h = Hash.new
	h[ 'name'] = 'color' ;
	a = INV::Attribute.new ( h );
	assert_equal( a.name, 'color' )

	a1= INV::Attribute.new ( a.db_pk )
	assert_equal( a.db_pk, a1.db_pk )
	assert_equal( a.name, a1.name )
    end


    
end
