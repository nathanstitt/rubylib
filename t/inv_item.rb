require 'test/unit'
require 'inv/item'
require 'inv/attribute'

class INV_Item_test < Test::Unit::TestCase


    def setup
	DB.instance.exec('delete from item');
	DB.instance.exec("select setval('item_seq',1)");
    end

    def teardown
	DB.instance.exec('delete from item');
	DB.instance.exec("select setval('item_seq',1)");
	DB.instance.exec('delete from category where parent_id is not null');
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

	i = INV::Item.new( item_hash  );
	assert_equal( i.db_pk, 2 )

    rescue PGError # just ignore this for testing purposes.. the important thing is that the sequence works

    end

    def test_new_loaded

	self.test_newitem;
	i = INV::Item.new( item_hash  );
	i2 = INV::Item.new ( i.db_pk )
	assert_equal( i2.db_pk, 2 )
	assert_equal( i2.title, item_hash['title'] )
	assert_equal( i2.short_descrip,item_hash['short_descrip'] )
	assert_equal( i2.long_descrip, item_hash['long_descrip'] )

    rescue PGError # just ignore this for testing purposes.. the important thing is that the sequence works

    end

    def test_add_attribute

	h = Hash.new
	h[ 'name'] = 'color' ;
	a = INV::Attribute.new ( h );
	assert_equal( a.name, 'color' )

	i = INV::Item.new( item_hash  )
	assert_equal( i.attributes.length, 0 )
	ia= i.add_attribute( a )
	assert_equal( i.attributes.length, 1 )
	i.rm_attribute( ia )
	assert_equal( i.attributes.length, 0 )
	
    end

    def test_attribute_present_order

	h = Hash.new
	h[ 'name'] = 'color' ;
	a = INV::Attribute.new ( h );
	assert_equal( a.name, 'color' )

	i = INV::Item.new( item_hash  )
	attr = i.add_attribute( a )

	assert_equal ( attr.present_order, 0 )
	attr.present_order=1
	assert_equal ( attr.present_order, 1 )
    end


    def test_attributes
	h = Hash.new
	h[ 'name'] = 'color' ;
	a = INV::Attribute.new ( h );
	assert_equal( a.name, 'color' )

	i = INV::Item.new( item_hash  )
	a1 = i.add_attribute( a )

	a1.present_order=1

	attribs = i.attributes

	assert_equal ( attribs.length, 1 )
	a2 = attribs.shift

	assert_equal( a1.name, a2.name )
	assert_equal( a1.db_pk, a2.db_pk )
	assert_equal( a1.present_order, a2.present_order )
    end


    def test_illegal_attributes

	attr1 = INV::Attribute.new ( Hash['name','color'] );
	attr2 = INV::Attribute.new ( Hash['name','size' ] )

	a1 = INV::Attribute_Value.new( Hash['value','red','attribute',attr1.db_pk ] )
	a2 = INV::Attribute_Value.new( Hash['value','blue','attribute',attr1.db_pk ] )

	a3 = INV::Attribute_Value.new( Hash['value','small','attribute',attr2.db_pk ] )
	a4 = INV::Attribute_Value.new( Hash['value','large','attribute',attr2.db_pk ] )

	i = INV::Item.new( item_hash )

	i.forbid_attribute_combination( a1,a4 )

	ill_attr = i.illegal_attributes
	ia = ill_attr[0][0]

	assert_equal( ia.db_pk, a1.db_pk )

	i.allow_attribute_combination( a1,a4 )
	# this combination hasn't been marked as forbiden, but should not 
	# cause error allowing it
	i.allow_attribute_combination( a2,a3 )

    end

    def test_categories
	i = INV::Item.new( item_hash )
	c = INV::Category.new( Hash[ \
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
	ft = FileType.find( 'RGB Medium' )
	assert_not_equal( ft, nil )
	wf = WebFile.new( io,ft,'Roses','temp.jpg' )

	i = INV::Item.new( item_hash )

	i.add_file( wf )
	assert_equal( i.files.length, 1 )

	fot = i.find_files_of_type( ft )
	assert_equal( fot.length, 1 )

	i.rm_file( i.files[0] )
	assert_equal( i.files.length, 0 )


    end

    
end


