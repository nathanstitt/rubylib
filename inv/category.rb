require 'db'
require 'util'
require 'inv/item'

module INV

class Category

    extend DB::Row
    DB_TABLE = 'category'
    DB_SEQ = 'category_seq'
    db_pk :id
    db_rows :parent_id, :name, :present_order

    def initialize( var )
	initialize_vars( var )
    end

    def parent
	if @parent == nil && @parent_id != nil
	    @parent = Category.new( @parent_id )
	end
	@parent
    end

    def set_parent( cat )
	if @parent != nil
	    parent.remove_child_category( self )
	end
	@parent_id = cat.db_pk
	@parent = nil
	DB.instance.exec( 'update category set parent_id = ' + cat.db_pk.to_s + ' where id = ' + db_pk.to_s );
    end



    def children
	if @children == nil
	    @children = Array.new
	    res = DB.instance.exec('select parent_id, name, present_order from category where id = ' + db_pk.to_s )
	    res.each do | tuple |
		@children.push( INV::Category.new( Util.DB2Hash( res, tuple ) ) )
	    end
	end
    end


  
    def remove_child_category( cat )
	if  @children != nil
	    @children.delete_if { |x| x.db_pk == cat.db_pk }
	end
    end

    private :remove_child_category

end


end # module INV
