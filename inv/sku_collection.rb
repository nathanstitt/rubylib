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
	    @ticket = ticket
	    read_skus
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

	def read_skus
	    @skus = Array.new
	    res = DB.instance.exec( sqlstmt )
	    res.each do | tuple |
		@skus.push( IndivSKU.new( Util.DB2Hash( res, tuple ) ) )
	    end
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

	def add( sku, qty, item=nil, category=nil )
	    ret = nil
	    found = false
	    @skus.each_index { |x| 
		s=@skus[x]
		if s.sku.db_pk == sku.db_pk
		    s.qty += qty
		    @skus.delete_at( x )
		    ret = s
		    break
		end
	    }
	    if ! ret
		item_id = item ? item.db_pk : nil
		category_id = category ? category.db_pk : nil
		ret = IndivSKU.new( Hash[ 'sku_id'=>sku.db_pk, 'qty'=> qty, 'item_id' => item_id, 'category_id' => category_id ] )
		DB.instance.exec( 'insert into ' << table << ' ( collection_id, ' <<  field_name << ' ) values ( ' << ret.db_pk.to_s << ',' <<  DB.quote( @ticket.to_s ) << ')' )
	    end
	    if ! @skus.empty?
		ret.present_order = @skus.first.present_order - 0.01
	    end
	    @skus.unshift( ret )
	    ret
	end

	def empty?
	    @skus.empty?
	end

	def get( id )
	    skus.each do | sku |
		return sku if sku.db_pk == id
	    end
	    nil
	end

	def rm( is )
	    @skus.each_index { |x| 
		s=@skus[x]
		if s.db_pk == is.db_pk
		    s.destroy
		    @skus.delete_at( x )
		end
	    }
	end


	def move( obj,up )
	    next_last = last = nil
	    if up
		coll = @skus
	    else
		coll = @skus.reverse
	    end

	    for is in coll
		$stderr.puts 'Testing: ' + obj.db_pk.to_s + ' == ' + is.db_pk.to_s + ' : ' + is.present_order.to_s
		
		if obj.db_pk == is.db_pk
$stderr.puts 'Found'
		    if last
$stderr.puts 'have last'
			if next_last
$stderr.puts 'have next_last ' + next_last.to_s + ' : ' + last.to_s
			    val = (next_last-last).to_f
			    val = (val/2)
			    val += last
			else
$stderr.puts 'no have last_next'
			    val = last - 0.01
			end
		    end
		    obj.present_order = val;
$stderr.puts val
		    read_skus
		    break
		end
		next_last = last if last
		last = is.present_order
	    end
	end
	private :move


	def move_up( obj )
	    move( obj,true )
	end

	def move_down( obj )
	    move( obj,false )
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

	def merge( cart )
	    for is in cart.skus
		self.add( is.sku, is.qty, is.item, is.category )
	    end
	end

    end # class UserCart


    class MyList < UserCart
	TABLE = 'my_list_collection'
	def table
	    TABLE
	end
    end # class UserCart

end # module INV
