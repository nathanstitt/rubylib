require 'inv/item_attribute'
require 'inv/category'
require 'inv/attribute'
require 'inv/attribute_value'
require 'inv/illegal_attributes'
require 'db'
require 'util'
require 'webfile'


module INV

class Item 
    extend DB::Row
    DB_TABLE = 'item'
    DB_SEQ = 'item_seq'
    DB_COLUMN_SPEC = 'item.id, item.code, item.title, item.short_descrip, item.long_descrip'
    db_pk :id
    db_rows :code, :title, :short_descrip, :long_descrip

    alias_method :name, :title
    def initialize( var )
	initialize_vars( var )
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
	    @skus.delete_if { |x| x.db_pk == sku.db_pk }
	end
    end
    
    def categories
	if ! @categories
	    @categories = Array.new
	    res = DB.instance.exec( 'select ' << Category::DB_COLUMN_SPEC << ' from ' << Category::DB_TABLE << \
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
	if  @attributes != nil
	    @attributes.push ( attr )
	end
    end

    def rm_attribute( attr )
	DB.instance.exec( 'delete from item_attributes where item_id = ' << db_pk.to_s << ' and attribute_id = ' << attr.db_pk.to_s );
	if  @attributes != nil
	    @attributes.delete_if { |x| x.db_pk == attr.db_pk }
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

    def sku_attributes
	ret = Array.new
	readskus if ! @skus
	for sku in @skus
	    for a in sku.attributes
		found = false
		for a1 in ret
		    if a.db_pk == a1.db_pk
			found = true
			break
		    end
		end
		ret.push( a ) if ! found
	    end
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
		$stderr.puts 'looking for: ' << attrib.name << ' in ' << sku.code
		if ! sku.attributes.include? attrib
		    $stderr.puts '    not found'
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

    def elgible_attributes( selected_values )
	attribs = Array.new

	for i in illegal_attributes
	    for sv in selected_values
		if i.selected.db_pk == sv.db_pk
		    attribs.push( i.illegal )
		end
	    end
	end

	first_pass = Array.new
	for sa in sku_attributes
	    found = false
	    for sv in selected_values
		if sv.attribute.db_pk == sa.first.db_pk
		    found = true
		    break
		end
	    end
	    if ! found
		first_pass.push ( sa )
	    end
	end
#	first_pass
	sku_attributes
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
	    if f.get_type.db_pk == type.db_pk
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
		while p != nil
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
	    if file.db_pk == f.db_pk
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
	    if file.db_pk == f.db_pk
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
	res = DB.instance.exec( 'select ' << WebFile::DB_COLUMN_SPEC << ' from ' << WebFile::DB_TABLE << ' where exists ( ' << \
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
	    @files.delete_if { |x| x.db_pk == file.db_pk }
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

    def readskus
	@skus = Array.new
	cur_sku = nil
	cur_attr=nil

	sid = ''
	aid = ''
	avid = ''
	res = DB.instance.exec('select ' << \
			       'sku.id as sid, ' << \
			       'attribute.id as aid, ' << \
			       'attribute_value.id as avid, ' << \
			       'sku.webonly, ' << \
			       'sku.code, ' << \
			       'sku.descrip, ' << \
			       'sku.um, ' << \
			       'sku.price1, sku.level1, ' << \
			       'sku.price2, sku.level2, ' << \
			       'sku.price3, sku.level3, ' << \
			       'sku.price4, sku.level4, ' << \
			       'sku.price5, sku.level5, ' << \
			       'sku.price6, sku.level6, ' << \
			       'attribute.name,  attribute.type_id, ' << \
			       'attribute_value.attribute_id, attribute_value.value ' << \
			       'from ' <<  \
			       'attribute right join (attribute_value ' << \
			       '  right join (sku_attribute_value ' << \
			       '  right join (sku ' << \
			       '  join sku_items on ( ' << \
			       'sku.id=sku_items.sku and sku_items.item = ' << db_pk.to_s << ' ) ) ' <<\
			       'on ' << \
			       '( sku_attribute_value.sku = sku.id ) ) ' << \
			       'on ' << \
			       '( attribute_value.id=sku_attribute_value.attribute_value ) ) ' << \
			       'on ' << \
			       '( attribute.id=attribute_value.attribute_id ) order by sku.code,attribute.id' )
	res.each do | tuple |
	    h =  Util.DB2Hash( res, tuple )

	    if tuple.first != sid
		sid = tuple.first
		h['id'] = sid
		cur_sku =  SKU.new( h )
		@skus.push( cur_sku )
	    end

	    if tuple[1] && tuple[1] != aid
		aid = tuple[1]
		h['id'] = aid
		cur_attr =  Attribute.find( h )
	    end

	    if tuple[2]
		h['id'] = tuple[2]
		tmp = AttributeValue.new( h )
		tmp.attribute = cur_attr
		cur_sku.push_attribute_value( tmp )
	    end
	end
	#	cur_sku[1].push( cur_attr ) if cur_attr
    end
    private :readskus

end

end # module inv
