require 'inv/item_attribute'
require 'inv/category'
require 'inv/attribute'
require 'inv/attribute_value'
require 'inv/illegal_attributes'
require 'inv/ItemBase'
require 'db'
require 'util'
require 'webfile'


module INV

class Item < ItemBase
    
    DB_TABLE = 'item'
    DB_SEQ = 'item_seq'
    DB_FIELDS = Array['id','code', 'title', 'short_descrip', 'long_descrip']
    include DB::Row

    alias_method :name, :title
    def initialize( var )
	initialize_vars( var )
	super( db_pk )
    end

    def skus
	readskus if ! @skus
	@skus
    end

    def add_sku( sku )
	readskus if ! @skus
	DB.instance.exec('insert into sku_items ( sku, item ) values (' << sku.db_pk.to_s << ',' << db_pk.to_s << ')' )
	@skus.push( sku )
    end

    def rm_sku( sku )
	DB.instance.exec('delete from sku_items where sku = ' << sku.db_pk.to_s << ' and item = ' << db_pk.to_s )
	if  @skus
	    @skus.delete( sku )
	end
    end
    
    def rm_all_skus
	DB.instance.exec('delete from sku_items where item = ' << db_pk.to_s )
	if  @skus
	    @skus.clear
	end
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
	    @breadcrumbs.concat( categories[0].breadcrumb )
	end
	@breadcrumbs
    end

    def add_attribute( attr )
	DB.instance.exec('insert into item_attributes ( item_id, attribute_id, present_order ) values ( ' << db_pk.to_s << ',' << attr.db_pk.to_s << ',0)' )
	if  @attributes
	    @attributes.push ( attr )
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
	    res = DB.instance.exec( 'select attribute.id, attribute.name, attribute.type_id from attribute, item_attributes where attribute.id = item_attributes.attribute_id and item_attributes.item_id = ' <<  db_pk.to_s << ' order by item_attributes.present_order' )
	    res.each do | tuple |
		@attributes.push( INV::Attribute.find( Util.DB2Hash( res, tuple ) ) )
	    end
	end
	@attributes
    end



    def forbid_attribute_combination( selected, illegal )
	DB.instance.exec( 'insert into illegal_attributes ( item, selected_value, illegal_value ) values ( ' <<  \
			 db_pk.to_s << ',' << \
			 selected.db_pk.to_s << ',' << \
			 illegal.db_pk.to_s << ')' );
    end

    def allow_attribute_combination( selected,illegal )
	DB.instance.exec( 'delete from illegal_attributes where item = ' << \
			 db_pk.to_s << ' and selected_value = ' << selected.db_pk.to_s << \
			 ' and illegal_value = ' << illegal.db_pk.to_s );
    end

    def illegal_attributes
	if ! @illegal_attributes
	    @illegal_attributes = Array.new
	    res = DB.instance.exec( 'select selected_value,illegal_value from illegal_attributes where item = ' << db_pk.to_s )
	    res.each do | tuple |
		@illegal_attributes.push( IllegalAttribute.new( \
							       INV::AttributeValue.new( tuple[0].to_i  ), \
							       INV::AttributeValue.new( tuple[1].to_i  ) \
							       ) );
	    end
	end
	@illegal_attributes
    end

    def sku_attributes( only_values=Array.new )
	ret = Array.new
	for sku in skus_having( only_values )
	    for a in sku.attributes
		found = false
		for a1 in ret
		    if a == a1
			found = true
			break
		    end
		end
		ret.push( a ) if ! found
	    end
	end
	ret
    end

    def skus_having( attribute_values )
	ret = Array.new
	readskus if ! @skus
	for sku in @skus
	    all = true
	    for attr_value in attribute_values
		if ! sku.has_attribute_value? ( attr_value )
		    all = false
		    break
		end
	    end
	    ret.push( sku ) if all
	end
	ret
    end


    def sku_attributes_valid?
	ret = false
	all_have = Array.new
	not_found = Array.new
	attributes = sku_attributes

	for attrib in attributes 
	    found = true
	    for sku in skus
#		$stderr.puts 'looking for: ' << attrib.name << ' in ' << sku.code
		if ! sku.attributes.include? attrib
#		    $stderr.puts '    not found'
		    not_found.push( sku )
		    found = false
		end
	    end
	    if found
		all_have.push( attrib )
	    end
	end

	if ! all_have.length.equal?( attributes.length ) && ! all_have.empty?
	    
	end

	true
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
	neworder = DB.instance.singleval( 'SELECT present_order-1 from item_attributes where present_order < ( select present_order from item_attributes where item_id = ' << db_pk.to_s << ' and attribute_id = ' << attr.db_pk.to_s << ' limit 1 ) order by present_order limit 1' )
	if ! neworder
	    neworder = 1
	end
	DB.instance.exec( 'update item_attributes set present_order = ' << neworder.to_s << ' where  item_id = ' << \
			 db_pk.to_s << ' and attribute_id = ' << attr.db_pk.to_s )
    end
    
    def move_attr_down( attr )
	neworder = DB.instance.singleval( 'SELECT present_order+1 from item_attributes where present_order > ( select present_order from item_attributes where item_id = ' << db_pk.to_s << ' and attribute_id = ' << attr.db_pk.to_s << ' limit 1 ) order by present_order limit 1' )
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

    def emblems
	if ! @emblems
	    @emblems = Array.new
	    for c in self.categories
		e = c.emblem
		@emblems.push( e ) if e
		p = c.parent
		while p
		    e = c.emblem
		    emblems.push( e ) if e
		    p = p.parent
		end
	    end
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

    def seti( i )
	@item=INV::Item.new( i )
    end

    def readskus
	@skus = read_skus( DB.instance )
    end
  #  private :readskus

end

end # module inv
