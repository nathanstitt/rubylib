require 'nas/db'
require 'nas/util'
require 'nas/inv/item'

module NAS

module INV

class Category

    DB_TABLE = 'category'
    DB_SEQ = 'category_seq'
    DB_FIELDS = Array['id', 'parent_id', 'name', 'emblem_id', 'present_order', 'short_descrip', 'long_descrip']
    include DB::Row

    def initialize( var )
	initialize_vars( var )
    end

    def Category.top_level
	cats = Array.new
	res = DB.instance.exec('select ' << fields <<  ' from ' << DB_TABLE << ' where parent_id = 0 order by present_order' )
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
		c = c.parent
	    end
	end
	@breadcrumbs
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

    def move_cat( up )
	p_last_po = last_po = nil
	sqlstmt = 'select id, present_order from category where parent_id = ' << @parent_id.to_s  << 'order by present_order'
	if up
	    sqlstmt += ' asc'
	else
	    sqlstmt += ' desc'
	end
	res = DB.instance.exec( sqlstmt )
	res.each do | tuple |
	    if tuple[0].to_i == db_pk
		if last_po
		    if p_last_po
			val = (p_last_po-last_po).to_f
			val = (val/2)
			val += last_po;
		    else
			val = last_po-0.01
		    end
		end
		self.send( "present_order=", val )
	    end
	    if last_po != nil
		p_last_po = last_po
	    end
	    last_po = tuple[1].to_f
	end
    end
    private :move_cat

    def move_up
	move_cat(true)
    end

    def move_down
	move_cat(false)
    end

    def is_root
	@parent_id == 0
    end

    def items( show_all=false )
	if  ! @items
	    @items = Array.new

	    sql = 'select ' << Item.fields << ' from ' << Item::DB_TABLE << ' where exists( ' <<
                  'select item.id from item_category where item_category.item = item.id and ' 

	    sql << '( item.qty is null or item.qty > 0 ) ' if ! show_all

	    sql <<  'and item_category.category = ' << db_pk.to_s << ')'
	    
	    res = DB.instance.exec( sql )
	    res.each do | tuple |
		@items.push( INV::Item.new( Util.DB2Hash( res, tuple ) ) )
	    end
	end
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
	    res = DB.instance.exec('select ' << fields << ' from ' << DB_TABLE << ' where parent_id = ' << db_pk.to_s << ' order by present_order asc' )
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
