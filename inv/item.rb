require 'inv/item_attribute'
require 'inv/category'
require 'inv/attribute'
require 'inv/attribute_value'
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
	@skus = read_skus( DB.instance )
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
 

    def read_attribute_order

	@attribute_order=Array.new
	first_arr = Array.new
	@attribute_order[1]= first_arr
	for attr in sku_attributes
	    first_arr.push( attr )
	end

	#for attr in attributes
	#    @attribute_order[ attr.db_pk.to_i ]= 1
	#end
	first_arr.uniq!
	res = DB.instance.exec( 'select attribute_id,display_order from attribute_order where item = ' << db_pk.to_s )
	res.each do | tuple |
	    aid = tuple.first.to_i 
	    order = tuple[1].to_i 
	    attr = nil
	    for a in first_arr
		if a.db_pk == aid
		    attr=a
		    first_arr.delete( a )
		    break
		end
	    end
	    if attr
		if ! @attribute_order[ order ]
		    @attribute_order[ order ] = Array.new
		end
		@attribute_order[ order ].push( attr)
	    end
	end
    end


    def attribute_order
	read_attribute_order if ! @attribute_order
	@attribute_order
    end

    def get_attribute_order(attribute)
	read_attribute_order if ! @attribute_order
	@attribute_order[ attribute.db_pk ]
    end

    def set_attribute_order(attribute,order)
	read_attribute_order if ! @attribute_order
	@attribute_order[ attribute.db_pk ] = order
	if order > 1
	    begin
		DB.instance.exec( 'insert into attribute_order (item,attribute_id,display_order) values ( ' << db_pk.to_s << ',' << attribute.db_pk.to_s << ',' << order.to_s << ')' )
	    rescue PGError
		DB.instance.exec( 'update attribute_order set display_order = ' << DB.quote( order ) << ' where item=' << db_pk.to_s << ' and attribute_id=' << attribute.db_pk.to_s  )
	    end
	else
	    DB.instance.exec( 'delete from attribute_order where item=' << db_pk.to_s << ' and attribute_id=' << attribute.db_pk.to_s  )
	end
    end

#     def sku_attributes
# 	if ! @sku_attributes
# 	    readskus if ! @skus
# 	    @sku_attributes = Array.new
# 	    for sku in @skus
# 		for attr in sku.attributes
# 		    @sku_attributes.push(attr) if ! @sku_attributes.include?( attr )
# 		end
# 	    end
# 	end
# 	@sku_attributes
#     end

    def sku_attribute_values
	if ! @sku_attribute_values
	    readskus if ! @skus
	    @sku_attribute_values = Array.new
	    for sku in @skus
		@sku_attribute_values.push( sku.attribute_values )
	    end
	    @sku_attribute_values.uniq!
	end
	@sku_attribute_values
    end

    def skus_with_attribute( attribute )
	ret=Array.new
	for sku in @skus
	    ret.push( sku ) if sku.has_attribute? attribute
	end
	ret
    end

    def skus_with_attribute_values( values )
	ret=Array.new
	for sku in @skus
	    ret.push( sku ) if sku.has_attribute_values? values
	end
	ret
    end

    def attribute_values_for_pass( pass, selected_vals )
	ret=Array.new
	attributes = attribute_order[ pass ]
	if attributes
	    for attrib in attributes
		for sku in skus_with_attribute_values( selected_vals )
		    ret.push( sku ) if sku.has_attribute? attrib
		end
	    end
	end
	ret
    end

#     def attributes_for_pass( pass, selected_vals )
# 	ret=Array.new
# 	possible_attribs = attribute_order[ pass ]

# 	return possible_attribs if pass==1

# 	winnowed_skus = Array.new

# #$stderr.puts 'Possible for pass ' << pass.to_s
# #possible_attribs.each{|a| $stderr.puts '       ' + a.name }

# #selected_vals.each{|a| $stderr.puts '       ' + a.value }

# 	if possible_attribs
# 	    for sku in @skus
# 		if sku.has_attribute_values?( selected_vals )
# 		    winnowed_skus.push( sku )
# 		else
		    
# 		end
# 	    end

# 	    for pa in possible_attribs
# #$stderr.puts '    testing ' << pa.name
# 		found = true
# 		for sku in winnowed_skus
# #$stderr.puts '       sku ' << sku.code << ' attr ' << pa.name << '  ' << sku.has_attribute?( pa ).to_s
# 		    if ! sku.has_attribute?( pa )
# 			found=false
# 			break
# 		    end
# #$stderr.puts '        sku ' << sku.code << ' ' << found.to_s

# 		end
# #$stderr.puts '         found: ' << found.to_s
# 		ret.push( pa ) if found && ! ret.include?( pa )
# 	    end
# 	end
# 	ret
#     end

# loop through each sku

# loop through each attribute pass

# for each attribute pass, ensure that sku has an attribute that can be selected

#     def invalid_skus
# 	ret=Array.new
# 	attr_order = attribute_order

# 	#loop through each sku
# 	for sku in @skus #.slice(0..4)

# #$stderr.puts 'testing sku ' << sku.code

# 	    # selected vals array that keeps track of each value we test for the sku
# 	    selected_vals = Array.new

# 	    # loop through each pass
# 	    for index in 1..attr_order.length-1

# 		# find all the attributes that are valid for this pass.
# 		attribs = attributes_for_pass( index, selected_vals )

# #$stderr.puts '   attribs for pass ' << index.to_s
# #attribs.each{|a| $stderr.puts '       ' + a.name }

# 		if ! attribs.empty?

# 		    if sku.has_attributes?( attribs )
# 			for av in sku.attribute_values
# 			    selected_vals.push( av ) if attribs.include?( av.attribute )
# 			end
# 		    else
# 			msg = sku.code + ' does not have all of attributes'
# 			attribs.each{ |a| msg<< ': ' << a.name }
# 			ret.push( msg )
# 		    end
# 		else
# 		    ret.push( sku.code + ' is unable to be displayed on pass ' + index.to_s )
# 		end
# 	    end
# 	end
# 	ret
#     end

    def skus_with_attribute_value( av )
	ret=Array.new
	for sku in @skus
	    ret.push( sku ) if sku.has_attribute_value? attribute
	end
	ret
    end

    def skus_with_attribute_values( av )
	ret=Array.new
	for sku in @skus
	    ret.push( sku ) if sku.has_attribute_values? av
	end
	ret
    end

#     def sku_attributes_valid?
# 	ret = false
# 	all_have = Array.new
# 	not_found = Array.new
# 	attributes = sku_attributes

# 	for attrib in attributes 
# 	    found = true
# 	    for sku in skus
# #		$stderr.puts 'looking for: ' << attrib.name << ' in ' << sku.code
# 		if ! sku.attributes.include? attrib
# #		    $stderr.puts '    not found'
# 		    not_found.push( sku )
# 		    found = false
# 		end
# 	    end
# 	    if found
# 		all_have.push( attrib )
# 	    end
# 	end

# 	if ! all_have.length.equal?( attributes.length ) && ! all_have.empty?
	    
# 	end

# 	true
#     end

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


    def readskus
	@skus = read_skus( DB.instance )
    end
  #  private :readskus

end

end # module inv
