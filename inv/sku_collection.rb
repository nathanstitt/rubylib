require 'nas/db'
require 'nas/inv/item'
require 'nas/inv/attribute'
require 'nas/www'

module NAS

module INV

    class IndivSKU

	DB_TABLE = 'sku_collection'
	DB_SEQ = 'sku_collection_seq'
	DB_FIELDS=Array['id','qty','present_order','sku_id','item_id','category_id','extra_info']
	include DB::Row

	attr_accessor :extra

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

	def htmlized_description
	    ret=sku.descrip
	    if ! extra_info.is_a? NilClass
		ret << '<div class="skuXinfo">' << NAS::WWW.nl2br( extra_info ) << '</div>'
	    end
	    ret
	end

	def description
	    sku.descrip+self.extra_info
	end

	def destroy
	    DB.instance.exec( 'delete from ' << DB_TABLE << ' where id = ' << db_pk.to_s )
	end


    end # class IndivSKU



    class SKU_Collection
	attr_reader :skus, :ticket

	attr_accessor :discount, :per_sku_savings

	def initialize( ticket )
	    @ticket = ticket
	    read_skus
	end

	def order_by_code( reverse )
	    if reverse
		@skus.sort!{ | a, b | b.sku.code <=> a.sku.code }
	    else
		@skus.sort!{ | a, b | a.sku.code <=> b.sku.code }
	    end
	end


	def order_by_desc( reverse )
	    if reverse
		@skus.sort!{ | a, b | b.sku.descrip.upcase <=> a.sku.descrip.upcase }
	    else
		@skus.sort!{ | a, b | a.sku.descrip.upcase <=> b.sku.descrip.upcase }
	    end
	end

	def order_by_um( reverse )
	    if reverse
		@skus.sort!{ | a, b | b.sku.um.upcase <=> a.sku.um.upcase }
	    else
		@skus.sort!{ | a, b | a.sku.um.upcase <=> b.sku.um.upcase }
	    end
	end

	def order_by_price( reverse,customer )
	    if reverse
		@skus.sort!{ | a, b | b.sku.price( customer ) <=> a.sku.price( customer ) }
	    else
		@skus.sort!{ | a, b | a.sku.price( customer ) <=> b.sku.price( customer ) }
	    end
	end


	def save_order
	    cnt = 5
	    @skus.reverse.each{ | s |
		s.present_order = cnt
		cnt+=5
	    }
	end

        def subtotal( user )
            sub = Money.new
            @skus.each{ | s | sub+=s.sku.price( user ) }
	    sub
        end

	def total_discount_savings
	    if @discount
		@discount
	    elsif @per_sku_savings
		@per_sku_savings
	    else
		Money.new
	    end
	end

	def discounted?
	    @discount || @per_sku_savings
	end

        def handling( user )
	    if user.has_payment_terms?
		return Money.new(5) if amount > 75
	    end
	    return Money.new
        end

        def shipping( user )
	    ret=Money.new
	    if ( user.reseller? )
		if ( amount < 25 )
		    ret=Money.new(4.75);
		elsif (amount < 50)
		    ret=Money.new(6.75);
		elsif  (amount < 100)
		    ret=Money.new(8.75);
		elsif  (amount < 150)
		    ret=Money.new(10.75);
		elsif  (amount < 200)
		    ret=Money.new(12.75);
		elsif  (amount < 250)
		    ret=Money.new(14.75);
		elsif  (amount < 300)
		    ret=Money.new(16.75);
		elsif  (amount < 350)
		    ret=Money.new(18.75);
		elsif  (amount < 400)
		    ret=Money.new(20.75);
		elsif  (amount < 500)
		    ret=Money.new(22.75);
		elsif  (amount < 750)
		    ret=Money.new(24.75);
		elsif  (amount < 1000)
		    ret=Money.new(amount*0.02);
		else 
		    ret=nil
		end
	    end
	    return ret
        end

        def tax( user )
	    subtotal(user) * 0.0654
        end

	def discount_amount
	    if @discount
		@discount
	    else
		Money.new
	    end
	end

        def total(user)
	    subtotal(user) + handling( user ) + shipping( user ) +  tax( user ) - discount_amount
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
	    DB.quote( @ticket.to_s ) + ') order by sku_collection.present_order desc'
	end

	def read_skus
	    @skus = Array.new
	    res = DB.instance.exec( sqlstmt )
	    res.each do | tuple |
		@skus.push( IndivSKU.new( Util.DB2Hash( res, tuple ) ) )
	    end
	end


	def add( sku, qty, item, category )
	    raise Error::CorpListDenied.new( sku,$u ) if ! $u.can_order?(sku,qty)
	    ret = nil
	    @skus.each_index { |x| 
		s=@skus[x]
		if s.sku.db_pk == sku.db_pk && s.extra_info.nil?
		    raise Error::CorpListDenied.new( sku ) if ! $u.can_order?( sku, s.qty+qty )
		    s.qty += qty
		    @skus.delete_at( x )
		    ret = s
		    break
		end
	    }
	    if ! ret
		ret = IndivSKU.new( Hash[ 'sku_id'=>sku.db_pk, 'qty'=> qty, 'item_id' => item.db_pk, 'category_id' => category.db_pk ] )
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

	def find( sku )
	    @skus.each { |ms| 
		return ms if ms.sku_id == sku.db_pk
	    }
	    return nil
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

	def add( sku, qty, item, category )
	    @skus.each { |ms| 
		return ms if ms.sku_id == sku.db_pk
	    }
	    
	    ret = IndivSKU.new( Hash[ 'sku_id'=>sku.db_pk, 'qty'=> qty, 'item_id' => item.db_pk, 'category_id' => category.db_pk ] )
	    DB.instance.exec( "insert into #{table} ( collection_id, #{field_name} ) values ( #{ret.db_pk.to_s},#{DB.quote( @ticket.to_s )} )" )

	    if @skus.empty?
		ret.present_order = 1
	    else
		ret.present_order = @skus.first.present_order + 1
	    end

	    @skus.unshift( ret )

	    ret
	end

    end # class UserCart


    class CorpList < SKU_Collection
	Info = Struct.new("CorpListInfo", :only_state, :max_qty, :interval )

	TABLE = 'corp_list_collection'
	FIELD_NAME = 'corp_id'


	def CorpList.set_extra(s, info )
	    res = DB.instance.exec( "update corp_list_collection set only_state=#{DB.quote( info.only_state )},max_qty=#{info.max_qty.to_i},interval=#{info.interval.to_i} where collection_id=#{DB.quote(s.to_s)}" )
	end

	def table
	    TABLE
	end
	def field_name
	    FIELD_NAME
	end

	def read_skus
	    @skus = Array.new
	    res = DB.instance.exec( "select #{IndivSKU::fields},cl.only_state,cl.max_qty,cl.interval from #{IndivSKU::DB_TABLE},corp_list_collection cl where cl.collection_id =  sku_collection.id and cl.corp_id = #{DB.quote( @ticket.to_s )} order by sku_collection.present_order desc" )
	    sz=IndivSKU::DB_FIELDS.size
	    res.each do | tuple |
		is=IndivSKU.new( Util.DB2Hash( res, tuple ) )
		is.extra=Info.new( tuple[sz], tuple[sz+1].to_i, tuple[sz+2].to_i )
		@skus.push( is )
	    end
	end


    end


end # module INV

end # module NAS
