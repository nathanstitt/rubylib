require 'nas/db'
require 'nas/util'
require 'nas/inv/item'

module NAS

module INV

class LightWeightCategory

    attr_reader :db_pk, :name, :short_descrip, :long_descrip
    def initialize( id, name,short,long )
	( @db_pk,@name,@short_descrip, @long_descrip ) = [ id,name,short,long ]
    end
    def light_weight?
	true
    end
    def breadcrumb
	if !@obj
	    @obj=Category.new(@db_pk)
	end
	@obj.breadcrumb
    end
end

class Category

    DB_TABLE = 'category'
    DB_SEQ = 'category_seq'
    DB_FIELDS = Array['id', 'parent_id', 'name', 'emblem_id', 'present_order', 'short_descrip', 'long_descrip']
    include DB::Row

    def initialize( var )
	initialize_vars( var )
    end

    def light_weight?
	false
    end

    def Category.top_level
	cats = Array.new
	res = DB.instance.exec('select ' << fields <<  ' from ' << DB_TABLE << ' where parent_id = 0 order by present_order, name' )
	res.each do | tuple |
	    cats.push( INV::Category.new( Util.DB2Hash( res, tuple ) ) )
	end
	cats
    end

    def breadcrumb
	if ! @breadcrumbs
	    @breadcrumbs = Array.new
	    c = self
	    while c
		@breadcrumbs.push( c )
		if c != c.parent
		    c = c.parent
		else
		    c = nil
		end
	    end
	end
	@breadcrumbs
    end

    def has_long_descrip?
	self.long_descrip && self.long_descrip.size > 5
    end

    def has_short_descrip?
	self.short_descrip && ! self.short_descrip.empty?
    end

    def emblem
	if ! @emblem && @emblem_id
	    @emblem = WebFile.new( @emblem_id )
	end
	@emblem
    end

    def emblem=( e )
	if ! e
	    rm_emblem
	else
	    @emblem = e
	    self.send( "emblem_id=", e.db_pk )
	end
    end

    def rm_emblem
	# FIXME
	res = DB.instance.exec('update ' << DB_TABLE << ' set emblem_id = null where id = ' + db_pk.to_s )
	emblem_id = nil 
	emblem.destroy
	@emblem_id = nil
    end

    def set_items_category
	if @items
	    @items.each{ | item | item.current_category=self }
	end
    end

    def move_item_up( item )
	NAS::Util.MoveCollection( self.items, item, true )
    end

    def move_item_down( item )
	NAS::Util.MoveCollection( self.items, item, false )
    end

    def move_up
	Util.MoveCollection( self.parent.children, self, true )
    end

    def move_down
	Util.MoveCollection( self.parent.children, self, false )
    end

    def is_root
	@parent_id == 0
    end

    def items_lite
	return @items_lite if @items_lite
	@items_lite=Array.new
	sql=<<-EOS
	  select
	     item.id,item.title, item.short_descrip,
	     web_file.location, web_file.height, web_file.width, web_file.descrip,
	     item_category.present_order,item.drawer_id
             from
	      item_category 
	      left outer join item on ( item.id = item_category.item )
	      left outer join item_file inner join web_file on ( web_file.file_type = 2 and web_file.id=item_file.web_file ) on ( item_file.item = item_category.item )
             where
	      item_category.category=#{db_pk} order by item_category.present_order asc
        EOS

	res = DB.instance.exec( sql )
	res.each do | row |
	    file=nil
	    if row[3]
		file=LightWeightWebFile.new( row[3], row[4].to_i,row[5].to_i,row[6])
	    end
	    item = LightWeightItem.new( row[0].to_i, row[1],row[2],file,row[8].to_i )
	    item.present_order=row[7].to_i
	    @items_lite.push(item)
	end
	@items_lite
    end

    def items( show_all=false )
	if  ! @items
	    @items = Array.new

	    sql = "select ic.present_order, #{Item.fields} from item_category ic, #{Item::DB_TABLE} where ic.item=item.id and ic.category=#{db_pk.to_s} "
	    sql << 'and ( item.qty is null or item.qty > 0 ) ' if ! show_all
	    sql <<  'and ic.category = ' << db_pk.to_s << ' order by ic.present_order asc'



# 	    sql = 'select ' << Item.fields << ' from ' << Item::DB_TABLE << ' where exists ( ' <<
#                   'select item.id from item_category where item_category.item = item.id and ' 
# 	    sql << '( item.qty is null or item.qty > 0 ) ' if ! show_all
# 	    sql <<  'and item_category.category = ' << db_pk.to_s << ' order by item_category.present_order asc)'
	    
	    res = DB.instance.exec( sql )
	    res.each do | tuple |
		itm=INV::Item.new( Util.DB2Hash( res, tuple ) )
		@items.push( itm )
		itm.present_order=tuple.first.to_i
	    end
	end
	set_items_category
	@items
    end

    def add_item( item )
	DB.instance.exec( 'insert into item_category ( item, category ) values ( ' << item.db_pk.to_s << ',' << db_pk.to_s << ')' )
	@items.push( item ) if  @items
    end

    def rm_item( item )
	DB.instance.exec( 'delete from item_category where item = ' << item.db_pk.to_s << ' and category = ' << db_pk.to_s )
	@items.delete( item ) if  @items
    end

    def parent
	if ( ! @parent ) && @parent_id
	    @parent = Category.new( @parent_id )
	end
	@parent
    end

    def set_parent( cat )
	parent.remove_child_category( self )
	@parent_id = cat.db_pk
	@parent = cat
	DB.instance.exec( 'update category set parent_id = ' << cat.db_pk.to_s << ' where id = ' << db_pk.to_s );
    end

    def children
	if ! @children
	    @children = Array.new
	    res = DB.instance.exec('select ' << fields << ' from ' << DB_TABLE << ' where parent_id = ' << db_pk.to_s << ' order by present_order asc, name asc' )
	    res.each do | tuple |
		@children.push( INV::Category.new( Util.DB2Hash( res, tuple ) ) )
	    end
	end
	@children
    end

    def remove_child_category( cat )
	if  @children
	    @children.delete( cat )
	end
    end


    protected :remove_child_category

end

end # module INV

end # module NAS
