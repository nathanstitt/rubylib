require 'nas/db'
require 'nas/inv/item'
require 'nas/inv/attribute'

module NAS

module INV

    class IndivSKU

	DB_TABLE = 'sku_collection'
	DB_SEQ = 'sku_collection_seq'
	DB_FIELDS=Array['id','qty','present_order','sku_id','item_id','category_id']
	include DB::Row

	def initialize( var )
	    initialize_vars( var )
	    self.present_order=1 if ! self.present_order
	end

	def sku
	    @sku = INV::SKU.new( sku_id ) if ! @sku
	    @sku
	end

	def item
	    @item = INV::Item.new( item_id ) if ! @item && item_id
	    @item
	end

	def category
	    @category = INV::Category.new( category_id ) if ! @category && category_id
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

        def subtotal( user )
            sub = 0.0
            @skus.each{ | s | sub+=Util.price( s.sku,user ).to_f }
            sprintf( "%.2f", sub )
        end

        def handling( user )
            if subtotal(user).to_f < 100
                '9.50'
            else
                '0.00'
            end
        end

        def shipping( user )
            if subtotal(user).to_f < 100
                '9.50'
            else
                '0.00'
            end
        end

        def tax( user )
            sprintf( "%.2f", ( subtotal(user).to_f * 0.0654 ) )
        end

        def total(user)
            sprintf( "%.2f", subtotal(user).to_f + handling( user ).to_f + shipping( user ).to_f + tax( user ).to_f )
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
	    DB.quote( @ticket.to_s ) + ') order by sku_collection.present_order desc, sku_collection.id desc'
	end

	def read_skus
	    @skus = Array.new
	    res = DB.instance.exec( sqlstmt )
	    res.each do | tuple |
		@skus.push( IndivSKU.new( Util.DB2Hash( res, tuple ) ) )
	    end
	end



	def add( sku, qty, item=nil, category=nil )
	    ret = nil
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
		DB.instance.exec( "insert into #{table} ( collection_id, #{field_name} ) values ( #{ret.db_pk.to_s},#{DB.quote( @ticket.to_s )} )" )
	    end
	    if @skus.empty?
		ret.present_order = 1
	    else
		ret.present_order = @skus.first.present_order + 1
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


	def move_up( obj )
	     Util.MoveCollection( @skus, obj, true )
	end

	def move_down( obj )
	     Util.MoveCollection( @skus, obj, false )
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


    class CorpList < SKU_Collection

	TABLE = 'corp_list_collection'
	FIELD_NAME = 'corp_id'

	def table
	    TABLE
	end
	def field_name
	    FIELD_NAME
	end

    end


end # module INV

end # module NAS
