require 'db'
require 'util'
require 'inv/item'

module INV

class Category

    extend DB::Row
    DB_TABLE = 'category'
    DB_SEQ = 'category_seq'
    DB_COLUMN_SPEC = 'category.id, category.parent_id, category.name, category.emblem_id, category.present_order, category.short_descrip, category.long_descrip'
    db_pk :id
    db_rows :parent_id, :name, :emblem_id, :present_order, :short_descrip, :long_descrip

    def initialize( var )
	initialize_vars( var )
    end

    def Category.top_level
	cats = Array.new
	res = DB.instance.exec('select ' + DB_COLUMN_SPEC + ' from ' + DB_TABLE + ' where parent_id = 0 order by present_order' )
	res.each do | tuple |
	    cats.push( INV::Category.new( Util.DB2Hash( res, tuple ) ) )
	end
	cats
    end

    def breadcrumb
	if @breadcrumbs == nil
	    @breadcrumbs = Array.new
	    c = self
	    while c != nil
		@breadcrumbs.push( c )
		c = c.parent
	    end
	end
	@breadcrumbs
    end

    def emblem
	if @emblem == nil && @emblem_id != nil
	    @emblem = WebFile.new( @emblem_id )
	end
	@emblem
    end

    def emblem=( e )
	@emblem = e
	self.send( "emblem_id=", e.db_pk )
    end

    def rm_emble
	@emblem = nil
	@emblem_id = nil
	DB.instance.exec( 'update catalog set emblem_id = null where id = ' + db_pk.to_s )
    end



    def move_up
	sqlstmt = 'SELECT present_order-1 from category where parent_id = ' + @parent_id.to_s + ' and present_order < ' + @present_order.to_s + ' limit 1 '
	neworder = DB.instance.singleval( sqlstmt )
	if neworder != nil
	    self.send( "present_order=", neworder )
	else
	    self.send( "present_order=", 1 )
	end
    end

    def move_down
	sqlstmt = 'SELECT present_order+1 from category where parent_id = ' + @parent_id.to_s + ' and present_order > ' + @present_order.to_s + ' limit 1 '
	neworder = DB.instance.singleval( sqlstmt )
	if neworder != nil
	    self.send( "present_order=", neworder )
	else
	    self.send( "present_order=", -1 )
	end
    end

    def is_root
	@parent_id == 0
    end

    def items
	if  @items == nil
	    @items = Array.new
	    res = DB.instance.exec( 'select ' + Item::DB_COLUMN_SPEC + ' from ' + Item::DB_TABLE + ' where exists( ' + \
				   'select item.id from item_category where item_category.item = item.id and item_category.category = ' + db_pk.to_s + ')' )
	    res.each do | tuple |
		@items.push( INV::Item.new( Util.DB2Hash( res, tuple ) ) )
	    end
	end
	@items
    end

    def add_item( item )
	DB.instance.exec( 'insert into item_category ( item, category ) values ( ' + item.db_pk.to_s + ',' + db_pk.to_s + ')' )
	if  @items != nil
	    @items.push( item )
	end
    end

    def rm_item( item )
	DB.instance.exec( 'delete from item_category where item = ' + item.db_pk.to_s + ' and category = ' + db_pk.to_s )
	if  @items != nil
	    @items.delete_if { |x| x.db_pk == item.db_pk }
	end
    end

    def parent
	if ( @parent == nil ) &&  @parent_id != nil
	    @parent = Category.new( @parent_id )
	end
	@parent
    end

    def set_parent( cat )
	if @parent != nil
	    parent.remove_child_category( self )
	end
	@parent_id = cat.db_pk
	@parent = cat
	DB.instance.exec( 'update category set parent_id = ' + cat.db_pk.to_s + ' where id = ' + db_pk.to_s );
    end

    def children
	if @children == nil
	    @children = Array.new
	    res = DB.instance.exec('select ' + DB_COLUMN_SPEC + ' from ' + DB_TABLE + ' where parent_id = ' + db_pk.to_s + ' order by present_order' )
	    res.each do | tuple |
		@children.push( INV::Category.new( Util.DB2Hash( res, tuple ) ) )
	    end
	end
	@children
    end

    def remove_child_category( cat )
	if  @children != nil
	    @children.delete_if { |x| x.db_pk == cat.db_pk }
	end
    end


    protected :remove_child_category

end


end # module INV
