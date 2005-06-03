require 'nas/inv/item_attribute'
require 'nas/inv/category'
require 'nas/inv/attribute'
require 'nas/inv/attribute_value'
require 'nas/inv/sku'
require 'nas/inv/item_base/ItemBase'
require 'nas/inv/item_drawer'
require 'nas/db'
require 'nas/util'
require 'nas/www/default-elements'

module NAS

module INV

class LightWeightItem
    attr_reader :db_pk, :title, :short_descrip, :thumbnail, :drawer
    attr_accessor :present_order
    def initialize( id, title,short,thumbnail,drawer_id )
	( @db_pk,@title,@short_descrip ) = [ id,title,short ]
	@drawer=ItemDrawer.get( drawer_id )
	if thumbnail
	    @thumbnail=thumbnail
	else
	    @thumbnail=NAS::WWW::IMG_BLANK_THUMB
	end
    end

    def has_thumbnail?
	@thumbnail==NAS::WWW::IMG_BLANK_THUMB
    end

    def light_weight?
	true
    end
end

class Item < ItemBase

    DB_TABLE = 'item'
    DB_SEQ = 'item_seq'
    DB_FIELDS = Array['id', 'title', 'short_descrip', 'long_descrip','qty','drawer_id']
    include DB::Row

    alias_method :name, :title
    def initialize( var )
	initialize_vars( var )
	super( db_pk.to_i )
    end

    def light_weight?
	false
    end

    def drawer
	ItemDrawer.get( self.drawer_id )
    end

    def add_sku( sku )
	db_add_sku( sku )
	skus.push( sku )
    end

    def rm_sku( sku )
	db_unlink_sku( sku )
	skus.delete( sku )
    end

    def has_short_descrip?
	self.short_descrip && ! self.short_descrip.empty?
    end

    def current_category=( cat )
	@cur_cat=cat
    end

    def present_order=( new_order )
	if @cur_cat
	    DB.instance.exec("update item_category set present_order=#{new_order.to_i} where category=#{@cur_cat.db_pk} and item=#{self.db_pk}")
	end
	@present_order = new_order
    end

    def present_order
	@present_order
    end

    def rm_all_skus
	DB.instance.exec('delete from sku_items where item = ' << db_pk.to_s )
	skus.clear
    end

    def webonly?
	for s in skus
	    return true if s.webonly
	end
	false
    end

    def db_unlink_sku(sku)
	DB.instance.exec('delete from sku_items where sku = ' << sku.db_pk.to_s << ' and item = ' << db_pk.to_s )
    end

    def db_add_sku( sku )
	DB.instance.exec('insert into sku_items ( sku, item ) values (' << sku.db_pk.to_s << ',' << db_pk.to_s << ')' )
    end


    def rm_discount( prefix='WEB' )
	for s in skus
	    if s.webonly?
		new_sku=nil
		matches = SKU.find( s.code.gsub( /#{prefix}X*/, '' ), false )
		new_sku=matches.first if ! matches.empty?
		if new_sku
		    db_unlink_sku( s )
		    s.destroy if s.items.empty?
		    begin
			db_add_sku( new_sku )
		    rescue Exception => ex
		    end
		end
	    end
	end
	refresh_skus
    end

    def make_discounted(  price, prefix='WEB' )
	for s in skus
	    if s.webonly?
		new_sku = s
	    else
		new_sku = s.create_clone( prefix + s.code )
		if ! new_sku
		    count=1
		    new_sku=SKU.find( prefix+('X'*count)+s.code ).first
		    while ! new_sku || ! new_sku.items.empty?
			count+=1
			new_sku=s.create_clone( prefix + ('X'*count) + s.code )
		    end
		end
		new_sku.webonly = true

		if price.has_key? 'percent'
		    new_price = Money.new( new_sku.price1 - ( new_sku.price1 * ( price['percent'].to_f / 100 ) ) )
		elsif price.has_key? 'level'
		    method = new_sku.method( 'price' + price['level'].to_s )
		    new_price = Money.new( method.call )
		else
		    new_price = Money.new( price['value'].to_f )
		end
		new_sku.price1=new_price
		for i in 2..6
		    new_sku.method( "price"+i.to_s+"=" ).call(new_price) if new_sku.method( "price"+i.to_s ).call < new_price
		end
		db_unlink_sku( s )
		db_add_sku( new_sku )
	    end
	end
	refresh_skus();

    end

    def default_category
	categories.first
    end
    def categories
	if ! @categories
	    @categories = Array.new
	    res = DB.instance.exec( 'select ' << Category.fields << ' from ' << Category::DB_TABLE << \
				   ' where exists ( ' << \
				   'select item_category.item from item_category where item_category.category ' \
				   '= category.id and item_category.item = ' \
				   << db_pk.to_s << ')' );
	    res.each do | tuple |
		@categories.push( INV::Category.new( Util.DB2Hash( res, tuple ) ) )
	    end
	end
	@categories
    end

    def breadcrumb
	if ! @breadcrumbs
	    @breadcrumbs = Array.new
	    @breadcrumbs.push( self )
	    c = categories
	    @breadcrumbs.concat( c.first.breadcrumb ) if ! c.empty?
	end
	@breadcrumbs
    end

    def add_attribute( attr )
	DB.instance.exec('insert into item_attributes ( item_id, attribute_id, present_order ) values ( ' << db_pk.to_s << ',' << attr.db_pk.to_s << ',0)' )
	if  @attributes
	    @attributes.push( attr )
	end
    end

    def rm_attribute( attr )
	DB.instance.exec( 'delete from item_attributes where item_id = ' << db_pk.to_s << ' and attribute_id = ' << attr.db_pk.to_s );
	if @attributes
	    @attributes.delete( attr )
	end
    end
	

     def attributes
 	if ! @attributes
 	    @attributes = Array.new
 	    res = DB.instance.exec( 'select attribute.id, attribute.name, attribute.type_id from attribute, item_attributes where ' << \
                                    'attribute.id = item_attributes.attribute_id and item_attributes.item_id = ' << \
                                    db_pk.to_s << ' order by item_attributes.present_order' )
 	    res.each do | tuple |
 		@attributes.push( INV::Attribute.find( Util.DB2Hash( res, tuple ) ) )
 	    end
 	end
 	@attributes
     end



    def have_match( attribute_values )
	for av in attribute_values
	    for sku in @skus
		if sku.first.attributes
		    
		end
	    end
	end
	false
    end



    def move_attr_up( attr )
	neworder = DB.instance.singleval( 'SELECT present_order-1 from item_attributes where ' << \
                                          'present_order < ( select present_order from item_attributes where item_id = ' << \
					  db_pk.to_s << ' and attribute_id = ' << attr.db_pk.to_s << ' limit 1 ) order by present_order limit 1' )
	if ! neworder
	    neworder = 1
	end
	DB.instance.exec( 'update item_attributes set present_order = ' << neworder.to_s << ' where  item_id = ' << \
			 db_pk.to_s << ' and attribute_id = ' << attr.db_pk.to_s )
    end
    
    def move_attr_down( attr )
	neworder = DB.instance.singleval( 'SELECT present_order+1 from item_attributes where ' << \
                                          'present_order > ( select present_order from item_attributes where item_id = '  << \
                                          db_pk.to_s << ' and attribute_id = ' << attr.db_pk.to_s << ' limit 1 ) order by present_order limit 1' )
	if ! neworder
	    neworder = 1
	end
	DB.instance.exec( 'update item_attributes set present_order = ' << neworder.to_s << ' where  item_id = ' << \
			 db_pk.to_s << ' and attribute_id = ' << attr.db_pk.to_s )
    end

    def find_files_of_type( type )
	ret = Array.new
	for f in self.files
	    if f.get_type == type
		ret.push( f )
	    end
	end
	ret
    end

    
    def has_thumbnail?
	self.thumbnail != NAS::WWW::IMG_BLANK_THUMB
    end

    def thumbnail
	self.files.each{ | f | return f if f.is_thumbnail? }
	NAS::WWW::IMG_BLANK_THUMB
    end

    def has_medium_pic?
	self.medium_pic != NAS::WWW::IMG_BLANK_THUMB
    end
    def num_medium_pics
	cnt=0
	self.files.each{ | f | cnt+=1 if f.is_rgb_medium? }
	return cnt
    end
    def medium_pic
	self.files.each{ | f | return f if f.is_rgb_medium? }
	NAS::WWW::IMG_BLANK_THUMB
    end

    def Item.get_thumb( item_id )
	res = DB.instance.exec( 'select ' << WebFile.fields << ' from ' << WebFile::DB_TABLE << ' where file_type = ' <<
                                           WWW::IMG_RGB_THUMBNAIL_T.db_pk.to_s << ' and exists ( ' << \
			       'select item_file.web_file from item_file where item_file.web_file = web_file.id and item_file.item = ' << \
			       item_id.to_s << ') order by web_file.present_order' );
	if res.num_tuples > 0
	    tuple = res[0]
	    return WebFile.new( Util.DB2Hash( res, tuple ) )
	else
	    return NAS::WWW::IMG_BLANK_THUMB
	end
    end

    def values_price_range( user, values )
	low = Money.new
	high = Money.new
	if values.empty?
	    pskus=self.skus
	else
	    pskus=skus_with_values( values )
	end
	pskus.each do | sku |
	    price = sku.price( user )
	    low = price if low > price || low.zero?
	    high = price if high < price
	end
	return Array[ low, high ]
    end

    def emblems
	if ! @emblems
	    @emblems = Array.new
	    self.categories.each{ |cat|
		cat.breadcrumb.each{ | c |
		    e = c.emblem
		    @emblems.push( e ) if e    
		}
	    }
	end
	@emblems
    end

    def move_file_up( file )
	last = 0
	for f in self.files
	    if file == f
		if last != 0
		    DB.instance.exec( 'update web_file set present_order = ' << (last-1 ).to_s << ' where id=' << file.db_pk.to_s )
		    self.read_files
		    break
		end
	    end
	    last = f.db_pk.to_i
	end
    end

    def move_file_down( file )
	last = 0
	for f in self.files.reverse
	    if file == f
		if last != 0
		    DB.instance.exec( 'update web_file set present_order = ' << (last+1 ).to_s << ' where id=' << file.db_pk.to_s )
		    self.read_files
		    break
		end
	    end
	    last = f.db_pk.to_i
	end
    end

    def add_file( file )
	DB.instance.exec( 'insert into item_file( web_file,item ) values ( ' << file.db_pk.to_s << ',' << db_pk.to_s << ' )' )
	if @files
	    @files.push( file )
	end
    end

    def read_files
	@files = Array.new
	res = DB.instance.exec( 'select ' << WebFile.fields << ' from ' << WebFile::DB_TABLE << ' where exists ( ' << \
			       'select item_file.web_file from item_file where item_file.web_file = web_file.id and item_file.item = ' << \
			       db_pk.to_s << ') order by web_file.present_order' );
	res.each do | tuple |
	    @files.push( WebFile.new( Util.DB2Hash( res, tuple ) ) )
	end
    end
    protected :read_files

    def rm_file( file )
	DB.instance.exec( 'delete from item_file where web_file = ' << file.db_pk.to_s << ' and item = ' << db_pk.to_s  )
	if @files
	    @files.delete( file )
	end
    end

    def files
	if ! @files
	    read_files
	end
	@files
    end
    def destroy
	for f in files
	    f.destroy
	end
	DB.instance.exec( 'delete from item where id = ' << db_pk.to_s )
    end


  #  private :readskus
    NON_EXISTENT_ITEM=Item.new( LocalConfig::NON_EXISTENT_ITEM )
end

end # module inv

end # module NAS
