require 'inv/item_attribute'
require 'inv/category'
require 'inv/attribute'
require 'inv/attribute_value'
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

    def initialize( var )
	initialize_vars( var )
    end

    def categories
	if @categories == nil
	    @categories = Array.new
	    res = DB.instance.exec( 'select ' + Category::DB_COLUMN_SPEC + ' from ' + Category::DB_TABLE + ' where exists ( ' + \
			     'select item_category.item from item_category where item_category.category = category.id and item_category.item = ' + db_pk.to_s + ')' );
	    res.each do | tuple |
		@categories.push( INV::Category.new( Util.DB2Hash( res, tuple ) ) )
	    end
	end
	@categories
    end

    def add_attribute( attr )
	DB.instance.exec('insert into item_attributes ( item_id, attribute_id, present_order ) values ( ' + db_pk.to_s + ',' + attr.db_pk.to_s + ',0)' )
	if  @attributes != nil
	    @attributes.push ( attr )
	end
    end

    def rm_attribute( attr )
	DB.instance.exec( 'delete from item_attributes where item_id = ' + db_pk.to_s + ' and attribute_id = ' + attr.db_pk.to_s );
	if  @attributes != nil
	    @attributes.delete_if { |x| x.db_pk == attr.db_pk }
	end
    end

    def attributes
	if  @attributes == nil
	    @attributes = Array.new

	    res = DB.instance.exec( 'select attribute.id, attribute.name, attribute.type_id from attribute, item_attributes where attribute.id = item_attributes.attribute_id and item_attributes.item_id = ' +  db_pk.to_s + ' order by item_attributes.present_order' )
	    res.each do | tuple |
		@attributes.push( INV::Attribute.find( Util.DB2Hash( res, tuple ) ) )
	    end
	end
	@attributes
    end

    def move_attr_up( attr )
	neworder = DB.instance.singleval( 'SELECT present_order-1 from item_attributes where present_order < ( select present_order from item_attributes where item_id = ' << db_pk.to_s << ' and attribute_id = ' << attr.db_pk.to_s << ' limit 1 ) order by present_order limit 1' )
	if neworder == nil
	    neworder = 1
	end
	DB.instance.exec( 'update item_attributes set present_order = ' << neworder.to_s << ' where  item_id = ' << \
			 db_pk.to_s << ' and attribute_id = ' << attr.db_pk.to_s )
    end
    
    def move_attr_down( attr )
	neworder = DB.instance.singleval( 'SELECT present_order+1 from item_attributes where present_order > ( select present_order from item_attributes where item_id = ' << db_pk.to_s << ' and attribute_id = ' << attr.db_pk.to_s << ' limit 1 ) order by present_order limit 1' )
	if neworder == nil
	    neworder = 1
	end
	DB.instance.exec( 'update item_attributes set present_order = ' << neworder.to_s << ' where  item_id = ' << \
			 db_pk.to_s << ' and attribute_id = ' << attr.db_pk.to_s )
    end


    def forbid_attribute_combination( selected, illegal )
	DB.instance.exec( 'insert into illegal_attributes ( item, selected_value, illegal_value ) values ( ' +  \
			 db_pk.to_s + ',' + \
			 selected.db_pk.to_s + ',' + \
			 illegal.db_pk.to_s + ')' );
    end

    def allow_attribute_combination( selected,illegal )
	DB.instance.exec( 'delete from illegal_attributes where item = ' + \
			 db_pk.to_s + ' and selected_value = ' + selected.db_pk.to_s + \
			 ' and illegal_value = ' + illegal.db_pk.to_s );
    end

    def illegal_attributes
	if  @illegal_attributes == nil
	    @illegal_attributes = Array.new
	    res = DB.instance.exec( 'select selected_value,illegal_value from illegal_attributes where item = ' + db_pk.to_s )
	    res.each do | tuple |
		@illegal_attributes.push( \
					 Array[ \
					     INV::AttributeValue.new( tuple[0].to_i  ), \
					     INV::AttributeValue.new( tuple[1].to_i  ) \
					 ] \
					 );
	    end
	end
	@illegal_attributes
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
	if @emblems == nil
	    @emblems = Array.new
	    for c in self.categories
		e = c.emblem
		@emblems.push( e ) if e != nil
		p = c.parent
		while p != nil
		    e = c.emblem
		    emblems.push( e ) if e != nil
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
		    DB.instance.exec( 'update web_file set present_order = ' + (last-1 ).to_s + ' where id=' + file.db_pk.to_s )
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
		    DB.instance.exec( 'update web_file set present_order = ' + (last+1 ).to_s + ' where id=' + file.db_pk.to_s )
		    self.read_files
		    break
		end
	    end
	    last = f.db_pk.to_i
	end
    end

    def add_file( file )
	DB.instance.exec( 'insert into item_file( web_file,item ) values ( ' + file.db_pk.to_s + ',' + db_pk.to_s + ' )' )
	if @files != nil
	    @files.push( file )
	end
    end

    def read_files
	@files = Array.new
	res = DB.instance.exec( 'select ' + WebFile::DB_COLUMN_SPEC + ' from ' + WebFile::DB_TABLE + ' where exists ( ' + \
			       'select item_file.web_file from item_file where item_file.web_file = web_file.id and item_file.item = ' + \
			       db_pk.to_s + ') order by web_file.present_order' );
	res.each do | tuple |
	    @files.push( WebFile.new( Util.DB2Hash( res, tuple ) ) )
	end
    end
    protected :read_files

    def rm_file( file )
	DB.instance.exec( 'delete from item_file where web_file = ' + file.db_pk.to_s + ' and item = ' + db_pk.to_s  )
	if @files != nil
	    @files.delete_if { |x| x.db_pk == file.db_pk }
	end
    end

    def files
	if @files == nil
	    read_files
	end
	@files
    end

    def destroy
	for f in files
	    f.destroy
	end
	DB.instance.exec( 'delete from item where id = ' + db_pk.to_s )
    end
end

end # module inv
