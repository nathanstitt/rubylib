require 'test/unit'
require 'nas/inv/sku'
require 'nas/inv/attribute'

class INV_SKU_test < Test::Unit::TestCase

    def setup
	NAS::DB.instance.exec('delete from item');
	NAS::DB.instance.exec("select setval('item_seq',1)");

	NAS::DB.instance.exec('delete from sku');
	NAS::DB.instance.exec("select setval('sku_seq',1)");
    end

    def teardown
	NAS::DB.instance.exec('delete from item');
	NAS::DB.instance.exec("select setval('item_seq',1)");

	NAS::DB.instance.exec('delete from sku');
	NAS::DB.instance.exec("select setval('sku_seq',1)");

	NAS::DB.instance.exec('delete from attribute');
	NAS::DB.instance.exec("select setval('attribute_seq',1)");

    end

    def test_find_sku
	s1 = NAS::INV::SKU.new( sku_hash )	
	sh = sku_hash
	sh['code'] = '0003'
	s2 = NAS::INV::SKU.new( sh )

	skus = NAS::INV::SKU.find( '000' )
	assert_equal( 2,skus.length )
    end

    def test_new_sku
	i = NAS::INV::Item.new( item_hash  )
	assert_equal( i.db_pk, 2 )
	s = NAS::INV::SKU.new( sku_hash )
	assert_equal( s.db_pk, 2 )
	s.webonly = false
	assert_equal( s.code,sku_hash['code'] )
	assert_equal( s.descrip,sku_hash['descrip'] )
	assert_equal( s.um,sku_hash['um'] )
	assert_equal( s.price1,sku_hash['price1'] )
	assert_equal( s.level1,sku_hash['level1'] )
	assert_equal( s.price2,sku_hash['price2'] )
    end

    def test_sku_item
	i = NAS::INV::Item.new( item_hash  )
	assert_equal( i.db_pk, 2 )
	s = NAS::INV::SKU.new( sku_hash )
	assert_equal( s.db_pk, 2 )	
	i.add_sku( s )
	assert_equal( i.skus.length, 1 )
	i.rm_sku( s )
	assert_equal( i.skus.length, 0 )
    end

    def test_attributes
	i = NAS::INV::Item.new( item_hash  )
	assert_equal( i.db_pk, 2 )
	s = NAS::INV::SKU.new( sku_hash )
	assert_equal( s.db_pk, 2 )
	assert_equal( s.attributes.length, 0 )
	a1 = NAS::INV::Attribute.find( Hash[ 'name', 'color','type_id',NAS::DEF::ATTR_MULTI_CHOICE ] )
	a2 = NAS::INV::AttributeValue.new( Hash['value','red','attribute_id',a1.db_pk ] )
	assert_equal( a2.attribute_id, a1.db_pk )
	s.add_attribute_val( a2 )
	assert_equal( s.attributes.length, 1 )
    end

    def test_attribute_order

	i = NAS::INV::Item.new( item_hash  )
	assert_equal( i.db_pk, 2 )
	s = NAS::INV::SKU.new( sku_hash )
	assert_equal( s.db_pk, 2 )
	assert_equal( s.attributes.length, 0 )
	a1 = NAS::INV::Attribute.find( Hash[ 'name', 'color','type_id',NAS::DEF::ATTR_MULTI_CHOICE ] )
	a2 = NAS::INV::AttributeValue.new( Hash['value','red','attribute_id',a1.db_pk ] )

	
	assert_equal( a2.attribute_id, a1.db_pk )

	s.add_attribute_val( a2 )
	i.add_sku( s )
	assert_equal( s.attributes.length, 1 )

	begin

	    i2 = NAS::INV::Item.new( i.db_pk )
	    assert_equal( 1, i2.sku_attributes.length )
	    i.set_attribute_order( a1, 2 )
	    assert_equal( 2,i.get_attribute_order( a1 ) )
	end

# 	attr1 = NAS::INV::Attribute.find ( Hash[ 'name', 'color','type_id',DEF::ATTR_MULTI_CHOICE ] );
# 	attr2 = NAS::INV::Attribute.find ( Hash[ 'name', 'Size','type_id',DEF::ATTR_MULTI_CHOICE ]  )

# 	i1 = NAS::INV::Item.new( item_hash )
# 	i1.add_attribute( attr1 )
# 	i1.add_attribute( attr2 )

# 	begin
# 	    i = NAS::INV::Item.new( i1.db_pk )

# 	    asses = i.sku_attributes

# 	    i.set_attribute_order( asses.first, 2 )

# 	    assert_equal( 2, i.get_attribute_order( asses.first ) )
# 	    assert_equal( 1,i.get_attribute_order( attr2 ) )

# 	end

# 	begin 
# 	    i = NAS::INV::Item.new( i1.db_pk )
# 	    assert_equal( i.get_attribute_order( attr1 ), 2 )

# 	    i.set_attribute_order( attr1, 1 )
# 	    assert_equal( i.get_attribute_order( attr1 ), 1 )
# 	end

    end

    def sku_hash
	Hash[ \
	    'code','0002', \
	    'descrip','flashlight, black, white beam, w/90 flash per minute', \
	    'um','each', \
	    'webonly',false, \
	    'price1',1.85, \
	    'level1',1, \
	    'price2',1.75, \
	    'level2',2, \
	    'price3',1.65, \
	    'level3',3, \
	    'price4',1.55, \
	    'level4',4, \
	    'price5',1.45, \
	    'level5',5, \
	    'price6',1.35, \
	    'level6',6 \
	];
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


