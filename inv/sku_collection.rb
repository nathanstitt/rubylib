require 'db'
require 'inv/item'
require 'inv/attribute'

module INV


    class IndivSKU

	DB_TABLE = 'sku_collection'
	DB_SEQ = 'sku_collection_seq'
	DB_FIELDS=Array['id','qty','present_order','sku_id','item_id','category_id']
	include DB::Row

	def initialize( var )
	    initialize_vars( var )
	end

	def sku
	    @sku = INV::SKU.new( sku_id ) if ! @sku
	    @sku
	end

	def item
	    @item = INV::Item.new( item_id ) if ! @item
	    @item
	end

	def category
	    @category = INV::Category.new( category_id ) if ! @category
	    @category
	end

	def destroy
	    DB.instance.exec( 'delete from ' << DB_TABLE << ' where id = ' << db_pk.to_s )
	end
    end # class IndivSKU



    class SKU_Collection
	attr_reader :skus, :ticket
	
	def initialize( ticket )
	    @skus = Array.new
	    @ticket = ticket
	    res = DB.instance.exec( sqlstmt )
	      res.each do | tuple |
		@skus.push( IndivSKU.new( Util.DB2Hash( res, tuple ) ) )
	    end
	end

	def each
	    for s in @skus
		yield(s)
	    end
	end

	def size
	    @skus.size
	end

	def sqlstmt
	    'select ' << IndivSKU::fields << ' from ' << IndivSKU::DB_TABLE << ' where exists( ' << \
	    'select sku_collection.id from ' << table << ' where ' << table << '.collection_id = sku_collection.id and ' << table << '.' << field_name << ' = ' << \
	    DB.quote( @ticket.to_s ) + ') order by sku_collection.present_order asc, sku_collection.id desc'
	end


	def move( obj, up )
	    p_last_po = last_po = nil
	    if up
		skus = @skus
	    else
		skus = skus.reverse
	    end
	    skus.each do | sku |
		if obj.db_pk == db_pk
		    if last_po
			if p_last_po
			    val = (p_last_po-last_po).to_f
			    val = (val/2)
			    val += last_po;
			else
			    val = last_po-0.01
			end
		    end
		    obj.present_order=val
		end
		if last_po != nil
		    p_last_po = last_po
		end
		last_po = sku.present_order
	    end
	end
	private :move

	def add( sku, item=nil, category=nil )
	    for s in @skus
		if s.db_pk == sku.db_pk
		    s.qty = s.qty+1
		    return s
		end
	    end
	    item_id = item ? item.db_pk : nil
	    category_id = category ? category.db_pk : nil
	    is = IndivSKU.new( Hash[ 'sku_id'=>sku.db_pk, 'qty'=> 1, 'item_id' => item_id, 'category_id' => category_id ] )
	    DB.instance.exec( 'insert into ' << table << ' ( collection_id, ' <<  field_name << ' ) values ( ' << is.db_pk.to_s << ',' <<  DB.quote( @ticket.to_s ) << ')' )
	    @skus.unshift( is )
	    is
	end

	def empty?
	    @skus.empty?
	end

	def rm( sku )
	    @skus.each_index { |x| 
		s=@skus[x]
		if s.db_pk == sku.db_pk
		    s.destroy
		    @skus.delete_at( x )
		end
	    }
	end

	def move_up( obj )
	    move_cat( obj,true )
	end

	def move_down
	    move_cat( obj,false )
	end

    end # class SKU_Collection



    class AnonCart < SKU_Collection
	TABLE = 'anon_cart_collection'
	FIELD_NAME = 'ticket'
	def table
	    TABLE
	end
	def field_name
	    FIELD_NAME
	end

    end # class AnonCart


    class UserCart < SKU_Collection
	TABLE = 'user_cart_collection'
	FIELD_NAME = 'user_id'
	def table
	    TABLE
	end
	def field_name
	    FIELD_NAME
	end
    end # class UserCart


end # module INV
