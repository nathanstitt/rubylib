require 'test/unit'
require 'inv/sku'
require 'inv/category'

class INV_Category_test < Test::Unit::TestCase


    def setup
	DB.instance.exec('delete from category');
	DB.instance.exec("select setval('category_seq',1)");
    end

    def teardown
	DB.instance.exec('delete from category');
	DB.instance.exec("select setval('category_seq',1)");
    end

    def test_new_category
	c = INV::Category.new( cat_hash )
	assert_equal( c.name, cat_hash['name'] )
    end

    def test_parent
	c = INV::Category.new( cat_hash )
	assert_equal( c.parent, nil )
    end


    def test_add_child
	c = INV::Category.new( cat_hash )

	cc = INV::Category.new( cat_hash )

	cc.set_parent( c )

	assert_equal( cc.parent.db_pk, c.db_pk )
    end

    def cat_hash
	Hash[ \
	    "parent",'', \
	    "name","General Merchandise" \
	]
    end
    

end


