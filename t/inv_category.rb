require 'test/unit'
require 'nas/inv/sku'
require 'nas/inv/category'

class INV_Category_test < Test::Unit::TestCase


    def setup
	NAS::DB.instance.exec('delete from category where parent_id is not null');
	NAS::DB.instance.exec('delete from item_category');
	NAS::DB.instance.exec('delete from item');
	NAS::DB.instance.exec("select setval('category_seq',1)");
    end

    def teardown
	NAS::DB.instance.exec('delete from category where parent_id is not null');
	NAS::DB.instance.exec('delete from item_category');
	NAS::DB.instance.exec('delete from item');
	NAS::DB.instance.exec("select setval('category_seq',1)")
    end

    def test_new_category
	c = NAS::INV::Category.new( cat_hash )
	assert_equal( c.name, cat_hash['name'] )
    end

    def test_parent
	c = NAS::INV::Category.new( cat_hash )
	p = NAS::INV::Category.new( 0 )
	assert_equal( c.parent.db_pk, p.db_pk )
    end


    def test_set_parent
	c = NAS::INV::Category.new( cat_hash )

	cc1 = NAS::INV::Category.new( cat_hash )

	cc1.set_parent( c )

	assert_equal( cc1.parent.db_pk, c.db_pk )

	assert_equal( c.children.length, 1 )

	cc2 = NAS::INV::Category.new( cat_hash )

	cc1.set_parent( cc2 )
	assert_equal( c.children.length, 0 )

	assert_equal( cc1.parent.db_pk, cc2.db_pk )
    end

    def test_emblem
	c = NAS::INV::Category.new( cat_hash )
	res = NAS::DB.instance.exec( 'select id,name from file_type limit 1' )
	id = res.getvalue( 0,0 ).to_i
	name = res.getvalue( 0,1 )
	io = File.open("/home/nas/code/allmedweb/www/img/roses.jpg", "r")
	ft = NAS::FileType.find( 'RGB Medium' )
	assert_not_equal( ft, nil )
	wf = NAS::WebFile.new( io,ft,'Roses','temp.jpg' )
	i = NAS::INV::Item.new( item_hash );
	c = NAS::INV::Category.new( cat_hash )
	c.add_item( i )
	assert_equal( c.items.length, 1 )
	assert_equal( c.items[0].db_pk, i.db_pk )

	c.emblem = wf
	assert( wf.db_pk, c.emblem.db_pk )
	ems = i.emblems
	assert( 1 , ems.length )
	assert( wf.db_pk, ems.at(0).db_pk )
    end


    def test_breadcrumb
	c = NAS::INV::Category.new( cat_hash )

	cc1 = NAS::INV::Category.new( cat_hash )

	cc1.set_parent( c )

	assert_equal( cc1.parent.db_pk, c.db_pk )

	assert_equal( c.children.length, 1 )

	cc2 = NAS::INV::Category.new( cat_hash )

	cc1.set_parent( cc2 )
	assert_equal( c.children.length, 0 )

	assert_equal( cc1.parent.db_pk, cc2.db_pk )

	crumbs = cc1.breadcrumb
	assert_equal( 3, crumbs.length )
	
    end

    def test_top_level_cats
	c = NAS::INV::Category.new( cat_hash )
	roots = NAS::INV::Category.top_level
	assert_equal(  1,roots.length )
	assert_equal( roots[0].db_pk, c.db_pk )
    end

    def test_add_item
	i = NAS::INV::Item.new( item_hash );
	c = NAS::INV::Category.new( cat_hash )

	c.add_item( i )
	assert_equal( c.items.length, 1 )
	assert_equal( c.items[0].db_pk, i.db_pk )
    end

    def test_rm_item
	i = NAS::INV::Item.new( item_hash );
	c = NAS::INV::Category.new( cat_hash )

	c.add_item( i )
	assert_equal( c.items.length, 1 )
	assert_equal( c.items[0].db_pk, i.db_pk )
	c.rm_item( i )
	assert_equal( c.items.length, 0 )
    end

    def cat_hash
	Hash[ \
	    "name","General Merchandise", \
	    'parent_id',0 \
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


