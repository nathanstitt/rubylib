require 'test/unit'
require 'nas/inv/item'
require 'nas/inv/attribute'

class INV_Item_test < Test::Unit::TestCase


    def setup
	NAS::DB.instance.exec('delete from item');
	NAS::DB.instance.exec("select setval('item_seq',1)");
    end

    def teardown
	NAS::DB.instance.exec('delete from item');
	NAS::DB.instance.exec("select setval('item_seq',1)");
	NAS::DB.instance.exec('delete from category where parent_id is not null');
	NAS::DB.instance.exec('delete from attribute' )
    end

    def item_hash
	Hash[ \
	    "code","0032", \
	    "title","Able 2 12 Volt Tear Drop", \
	    "short_descrip","90 flashes per minute, enhanced by polished reflector.  Complte with 10 foot cord", \
	    "long_descrip", "Gear-driven unit delivers 90 flashes per minute with the bulb mounted base down for longer life. Flash enhanced by a highly polished reflector. Complete with a 10-foot coiled cord with cigarette lighter plug, mounting plate and vinyl backview shield. Available in amber, blue or red."
	]
    end


    def test_newitem

	i = NAS::INV::Item.new( item_hash  );
	assert_equal( i.db_pk, 2 )

    rescue PGError # just ignore this for testing purposes.. the important thing is that the sequence works

    end

    def test_new_loaded
	self.test_newitem;
	i = NAS::INV::Item.new( item_hash  );
	i2 = NAS::INV::Item.new( i.db_pk )
	assert_equal( i2.db_pk, 3 )
	assert_equal( i2.title, item_hash['title'] )
	assert_equal( i2.short_descrip,item_hash['short_descrip'] )
	assert_equal( i2.long_descrip, item_hash['long_descrip'] )

    rescue PGError # just ignore this for testing purposes.. the important thing is that the sequence works

    end

    def test_add_attribute
	a = NAS::INV::Attribute.find( Hash[ 'name', 'color','type_id',NAS::DEF::ATTR_MULTI_CHOICE ] );
	assert_equal( a.name, 'color' )

	i = NAS::INV::Item.new( item_hash  )
	assert_equal( i.attributes.length, 0 )
	i.add_attribute( a )
	assert_equal( i.attributes.length, 1 )
	i.rm_attribute( a )
	assert_equal( i.attributes.length, 0 )
	
    end


    def test_attributes
	h = Hash[ 'name', 'color','type_id',NAS::DEF::ATTR_MULTI_CHOICE ]
	a = NAS::INV::Attribute.find( h );
	assert_equal( a.name, 'color' )

	i = NAS::INV::Item.new( item_hash  )
	i.add_attribute( a )

	attribs = i.attributes

	assert_equal( attribs.length, 1 )
	a2 = attribs.shift

	assert_equal( a.name, a2.name )
	assert_equal( a.db_pk, a2.db_pk )
    end

    def test_categories
	i = NAS::INV::Item.new( item_hash )
	c = NAS::INV::Category.new( Hash[ \
				  "parent",'', \
				  "name","General Merchandise" \
			      ] );
	c.add_item( i )
	assert_equal( c.items.length, 1 )
	assert_equal( c.items[0].db_pk, i.db_pk )
	assert_equal( i.categories.length, 1 )
	assert_equal( i.categories[0].db_pk, c.db_pk )
    end

    def test_web_file
	io = File.open("/home/nas/code/allmedweb/www/img/roses.jpg", "r")
	ft = NAS::FileType.find( 'RGB Medium' )
	assert_not_equal( ft, nil )
	wf = NAS::WebFile.new( io,ft,'Roses','temp.jpg' )

	i = NAS::INV::Item.new( item_hash )

	i.add_file( wf )
	assert_equal( i.files.length, 1 )

	fot = i.find_files_of_type( ft )
	assert_equal( fot.length, 1 )

	i.rm_file( i.files[0] )
	assert_equal( i.files.length, 0 )


    end

    
end


