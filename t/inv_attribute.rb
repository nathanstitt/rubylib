require 'test/unit'
require 'inv/attribute'
require 'defaults'

class INV_Attribute_test < Test::Unit::TestCase
    def setup
	DB.instance.exec('delete from attribute');
	DB.instance.exec("select setval('attribute_seq',1)");
    end

    def teardown
	DB.instance.exec('delete from attribute');
	DB.instance.exec("select setval('attribute_seq',1)");
    end

    def test_newattrib
	a = INV::Attribute.find( attr_hash );
	assert_equal( a.name, 'color' )
    rescue
	puts DB.instance.last_sql
    end


    def test_newattrib_id
	a = INV::Attribute.find( attr_hash );
	assert_equal( a.name, 'color' )

	a1= INV::Attribute.find( a.db_pk )
	assert_equal( a.db_pk, a1.db_pk )
	assert_equal( a.name, a1.name )
    end

    def test_attrib_type
	
	a = INV::Attribute.find( attr_hash )
	assert_kind_of( INV::MultiChoiceAttribute,a )
	assert_equal( DEF::ATTR_MULTI_CHOICE , a.type_id )

    end

    def attr_hash
	Hash[ 'name', 'color','type_id',DEF::ATTR_MULTI_CHOICE ]
    end


end


