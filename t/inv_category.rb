require 'test/unit'
require 'inv/sku'
require 'inv/category'

class INV_Category_test < Test::Unit::TestCase


    def setup
	DB.instance.exec('delete from category where parent_id is not null');
	DB.instance.exec('delete from item_category');
	DB.instance.exec('delete from item');
	DB.instance.exec("select setval('category_seq',1)");
    end

    def teardown
	DB.instance.exec('delete from category where parent_id is not null');
	DB.instance.exec('delete from item_category');
	DB.instance.exec('delete from item');
	DB.instance.exec("select setval('category_seq',1)")
    end

    def test_new_category
	c = INV::Category.new( cat_hash )
	assert_equal( c.name, cat_hash['name'] )
    end

    def test_parent
	c = INV::Category.new( cat_hash )
	assert_equal( c.parent, nil )
    end


    def test_set_parent
	c = INV::Category.new( cat_hash )

	cc1 = INV::Category.new( cat_hash )

	cc1.set_parent( c )

	assert_equal( cc1.parent.db_pk, c.db_pk )

	assert_equal( c.children.length, 1 )

	cc2 = INV::Category.new( cat_hash )

	cc1.set_parent( cc2 )
	assert_equal( c.children.length, 0 )

	assert_equal( cc1.parent.db_pk, cc2.db_pk )
    end


    def test_breadcrumb
	c = INV::Category.new( cat_hash )

	cc1 = INV::Category.new( cat_hash )

	cc1.set_parent( c )

	assert_equal( cc1.parent.db_pk, c.db_pk )

	assert_equal( c.children.length, 1 )

	cc2 = INV::Category.new( cat_hash )

	cc1.set_parent( cc2 )
	assert_equal( c.children.length, 0 )

	assert_equal( cc1.parent.db_pk, cc2.db_pk )

	crumbs = cc1.breadcrumb
	assert_equal( 2, crumbs.length )
	
    end

    def test_top_level_cats
	c = INV::Category.new( cat_hash )
	roots = INV::Category.top_level
	assert_equal(  1,roots.length )
	assert_equal( roots[0].db_pk, c.db_pk )
    end

    def test_add_item
	i = INV::Item.new( item_hash );
	c = INV::Category.new( cat_hash )

	c.add_item( i )
	assert_equal( c.items.length, 1 )
	assert_equal( c.items[0].db_pk, i.db_pk )
    end

    def test_rm_item
	i = INV::Item.new( item_hash );
	c = INV::Category.new( cat_hash )

	c.add_item( i )
	assert_equal( c.items.length, 1 )
	assert_equal( c.items[0].db_pk, i.db_pk )
	c.rm_item( i )
	assert_equal( c.items.length, 0 )
    end

    def cat_hash
	Hash[ \
	    "name","General Merchandise" \
	]
    end
    
    def item_hash
	Hash[ \
	    "code","0032", \
	    "title","Able 2 12 Volt Tear Drop", \
	    "short_descrip","90 flashes per minute, enhanced by polished reflector.  Complte with 10 foot cord", \
	    "long_descrip", "Gear-driven unit delivers 90 flashes per minute with the bulb mounted base down for longer life. Flash enhanced by a highly polished reflector. Complete with a 10-foot coiled cord with cigarette lighter plug, mounting plate and vinyl backview shield. Available in amber, blue or red."
	]
    end
end


