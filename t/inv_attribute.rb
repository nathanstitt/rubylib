require 'test/unit'
require 'nas/inv/attribute'
require 'nas/defaults'

class INV_Attribute_test < Test::Unit::TestCase
    def setup
	NAS::DB.instance.exec('delete from attribute');
	NAS::DB.instance.exec("select setval('attribute_seq',1)");
    end

    def teardown
	NAS::DB.instance.exec('delete from attribute');
	NAS::DB.instance.exec("select setval('attribute_seq',1)");
    end

    def test_newattrib
	a = INV::Attribute.find( attr_hash );
	assert_equal( a.name, 'color' )
    rescue
	puts NAS::DB.instance.last_sql
    end


    def test_newattrib_id
	a = NAS::INV::Attribute.find( attr_hash );
	assert_equal( a.name, 'color' )

	a1= NAS::INV::Attribute.find( a.db_pk )
	assert_equal( a.db_pk, a1.db_pk )
	assert_equal( a.name, a1.name )
    end

    def test_attrib_type
	
	a = NAS::INV::Attribute.find( attr_hash )
	assert_kind_of( NAS::INV::MultiChoiceAttribute,a )
	assert_equal( NAS::DEF::ATTR_MULTI_CHOICE , a.type_id )

    end

    def attr_hash
	Hash[ 'name', 'color','type_id',NAS::DEF::ATTR_MULTI_CHOICE ]
    end


end


