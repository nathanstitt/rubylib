require 'nas/dbtables/dbtables'
require 'nas/db'
require 'nas/file'
require 'nas/inv/item'
require 'nas/inv/attribute'
require 'nas/www'

module NAS

module INV

    class SkuRef < DBTables::SkuCollection
	
	attr_accessor :extra
	
	def initialize( var )
	    super( var )
	end

	def SkuRef.load( var, sku, item, category )
	    sr=SkuRef.new( var )
	    sr.set_objs( sku,item,category)
	    return sr
	end

	def set_objs( sku,item,category )
	    ( @sku, @item, @category ) = [ sku, item, category ]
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
	    if ! extra_info.nil?
		ret << '<div class="skuXinfo">' << NAS::WWW.nl2br( extra_info ) << '</div>'
	    end
	    ret
	end

	def description
	    if self.extra_info && ! self.extra_info.empty?
		sku.descrip+"\n"+self.extra_info
	    else
		sku.descrip
	    end
	end

	def destroy
	    DB.instance.exec( "delete from #{table} where id = #{db_pk}" )
	end


    end # class SkuRef



    class SKU_Collection

	attr_reader :ticket, :refs

	attr_accessor :discount, :per_sku_savings, :zip, :user

	def initialize( ticket )
	    @ticket = ticket
	    read_refs
	end

	def order_by_code( reverse )
	    if reverse
		@refs.sort!{ | a, b | b.sku.code <=> a.sku.code }
	    else
		@refs.sort!{ | a, b | a.sku.code <=> b.sku.code }
	    end
	end

	def order_by_desc( reverse )
	    if reverse
		@refs.sort!{ | a, b | b.sku.descrip.upcase <=> a.sku.descrip.upcase }
	    else
		@refs.sort!{ | a, b | a.sku.descrip.upcase <=> b.sku.descrip.upcase }
	    end
	end

	def order_by_um( reverse )
	    if reverse
		@refs.sort!{ | a, b | b.sku.um.upcase <=> a.sku.um.upcase }
	    else
		@refs.sort!{ | a, b | a.sku.um.upcase <=> b.sku.um.upcase }
	    end
	end

	def order_by_price( reverse )
	    if reverse
		@refs.sort!{ | a, b | b.sku.price( @user ) <=> a.sku.price }
	    else
		@refs.sort!{ | a, b | a.sku.price( @user ) <=> b.sku.price }
	    end
	end


	def save_order
	    cnt = 5
	    @refs.each{ | s |
		s.present_order = cnt
		cnt+=5
	    }
	end

        def subtotal
            sub = Money.new
            @refs.each do | s |
		if s.sku.discounted?
		    sub+=s.sku.discount_price*s.qty
		else
		    sub+=s.sku.price( @user )*s.qty
		end
	    end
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

        def handling
	    if @user && ( @user.open_billing? || @user.reseller? ) && self.subtotal < 75
		return Money.new( 5 )
	    else
		return Money.new
	    end
	end

        def shipping
	    ret=Money.new
	    amount=subtotal
	    if @user.nil? || ( ! @user.reseller? && ! @user.open_billing? )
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
		else
		    ret=Money.new(amount*0.02);
		end
	    end
	    return ret
        end

	def tax_rate
	    if @user && user.logged_in?
		return @user.tax_rate
	    elsif @zip
		rate = NAS::SalesTax.get_rate( @zip )
		if rate
		    return rate
		else
		    return Money.new
		end
	    end
	    return Money.new
	end

        def tax
	    return subtotal * tax_rate
        end

	def charges
	    h=Hash.new
	    if @user && ( @user.reseller? || @user.open_billing? )
		h['Fuel Surcharge']=NAS::LocalConfig::FUEL_SURCHARGE if NAS::LocalConfig::FUEL_SURCHARGE > 0
	    end
	    h['Shipping']=self.shipping if self.shipping > 0
	    h["#{sprintf('%.3f',tax_rate*100)}% Tax"]=self.tax if self.tax > 0
	    h['Handling']=self.handling if self.handling > 0
	    return h
	end

	def total_charges
	    tot=Money.new
	    self.charges.each{ | n,v | tot+=v }
	    return tot
	end

	def discount_amount
	    if @discount
		@discount
	    else
		Money.new
	    end
	end

        def total
	    tot = subtotal + total_charges - discount_amount
	    if tot < 0
		tot=Money.new
	    end
	    return tot
        end

	def each
	    for s in @refs
		yield(s)
	    end
	end

	def size
	    @refs.size
	end


	def clear
	    @refs.each{ | ref | ref.destroy }
	    @refs=Array.new
	end

	def read_refs
	    @refs = Array.new
	    sql=<<-EOS
	  select
	     sku_collection.id,sku_collection.item_id,sku_collection.qty,sku_collection.extra_info,sku_collection.present_order,sku_collection.category_id,sku_collection.sku_id,
	     sku.code, sku.descrip, sku.um, sku.price1, sku.level1, sku.price2, sku.level2, sku.price3, sku.level3,
	     sku.price4, sku.level4, sku.price5, sku.level5, sku.price6, sku.level6,
	     item.title, item.short_descrip,
	     web_file.location, web_file.height, web_file.width, web_file.descrip,item.drawer_id,
	     sku.category
           from
	     #{self.table}
	      left outer join sku_collection on #{self.table}.collection_id = sku_collection.id 
              left outer join sku on ( sku.id = sku_collection.sku_id )
	      left outer join item on ( item.id = sku_collection.item_id )
	      left outer join item_file inner join web_file on ( web_file.file_type = 2 and web_file.id=item_file.web_file ) on ( item_file.item = sku_collection.item_id )
           where
              #{table}.collection_id = sku_collection.id and #{table}.#{field_name}=#{DB.quote( @ticket.to_s )} order by sku_collection.present_order asc
           EOS
	    res = DB.instance.exec( sql )
	    res.each do | row |
		file=nil
		if row[24]
		    file=LightWeightWebFile.new( row[24], row[25].to_i,row[26].to_i,row[27])
		end
		sku=LightWeightSKU.new( row[6].to_i, row[7], row[8],row[9],row[ 10...21 ] )
		item = LightWeightItem.new( row[1].to_i, row[22],row[23],file,row[28].to_i )
		category = LightWeightCategory.new( row[5].to_i,row[29],nil,nil )
		h=Util.DB2Hash( res, row[0...10] )
		h['id']=row[0].to_i

		sr=SkuRef.load( h, sku,item,category )
		@refs.push( sr )
            end
	end

	def includes?(sku)
	    if find(sku).nil?
		return false
	    else
		return true
	    end
	end

	def sort( &block )
	    @refs.sort!{ | x,y | block.call( x,y ) }
	end

	def empty?
	    @refs.empty?
	end

	def find( sku )
	    @refs.each { |ms| 
		return ms if ms.sku_id == sku.db_pk
	    }
	    return nil
	end
	def qty_of_sku( sku )
	    ref=find( sku )
	    if ref
		return ref.qty
	    else
		return 0
	    end
	end
	def get( id )
	    @refs.each do | ref |
		return ref if ref.db_pk == id
	    end
	    nil
	end

	def allow_add?( *vars )
	end

	def default_present_order
	    ret=1000
	    @refs.each{ | ref |
		ret = ref.present_order-1 if ref.present_order <= ret
	    }
	    ret
	end

	def add( sku, qty, item, category )
	    allow_add? sku, qty
	    ret = nil
	    return ret if sku.price( @user ).zero?
	    @refs.each_index { |x| 
		s=@refs[x]
		if s.sku.db_pk == sku.db_pk && s.extra_info.nil?
		    allow_add?(sku, s.qty+qty )
		    s.qty += qty
		    @refs.delete_at( x )
		    ret = s
		    break
		end
	    }
	    if ret.nil?
		ret = SkuRef.new( Hash[ 'sku_id'=>sku.db_pk, 'qty'=> qty, 'item_id' => item.db_pk, 'category_id' => category.db_pk,'present_order'=> default_present_order ] )
		DB.instance.exec( "insert into #{table} ( collection_id, #{field_name} ) values ( #{ret.db_pk.to_s},#{DB.quote( @ticket.to_s )} )" )
	    end
	    @refs.unshift( ret )
	    ret
	end

	def rm( is )
	    @refs.each_index { |x| 
		s=@refs[x]
		if s.db_pk == is.db_pk
		    s.destroy
		    @refs.delete_at( x )
		end
	    }
	end

	def move_up( obj )
	     Util.MoveCollection( @refs, obj, true )
	end

	def move_down( obj )
	     Util.MoveCollection( @refs, obj, false )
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

	def initialize( usr )
	    super( usr.db_pk )
	    self.user=usr
	end
	
	def field_name
	    FIELD_NAME
	end

	def allow_add?( sku, qty )
	    raise Error::CorpListDenied.new( sku,user ) if @user && ! @user.can_order?(sku,qty)
	end

	def merge( cart )
	    for is in cart.refs
		begin
		    ref=self.add( is.sku, is.qty, is.item, is.category )
		    ref.extra_info=is.extra_info if ! is.extra_info.nil?
		rescue Error::CorpListDenied
		
		end
	    end
	    cart.clear
	end

    end # class UserCart


    class MyList < UserCart
	TABLE = 'my_list_collection'
	def table
	    TABLE
	end

	def initialize( usr )
	    super( usr )
	    self.user=usr
	end
    end # class MyList



    class QuickList < UserCart
	TABLE = 'quick_list_collection'
	def table
	    TABLE
	end

	def initialize( usr )
	    super( usr )
	    self.user=usr
	end
    end # class QuickList


    class CorpList < SKU_Collection
	class Info
	    attr_reader :only_state, :max_qty, :interval
	    def initialize( st,qty,int )
		@only_state=st
		@max_qty=qty
		@interval=int
	    end
	    def to_s
		ret=''
		ret+=" Only States #{only_state}" if only_state && ! only_state.empty?
		ret+=" No More than #{max_qty}" if max_qty && max_qty > 0
		ret+=" every #{interval} days" if interval && interval > 0
		return ret
	    end
	    def numerical_limit
		ret=''
		ret+=" #{max_qty}/#{interval}" if ( max_qty && max_qty > 0 ) && ( interval && interval > 0 )
		return ret
	    end
	end

	TABLE = 'corp_list_collection'
	def table
	    TABLE
	end

	FIELD_NAME = 'corp_id'
	def field_name
	    FIELD_NAME
	end

	def initialize( pk, usr )
	    super( pk )
	    self.user=usr
	end

	def default_present_order
	    ret=1000
	    @refs.each{ | ref |
		ret = ref.present_order-1 if ref.present_order < ret
	    }
	    ret
	end

	def CorpList.set_extra( s, info )
	    res = DB.instance.exec( "update corp_list_collection set only_state=#{DB.quote( info.only_state )},max_qty=#{info.max_qty.to_i},interval=#{info.interval.to_i} where collection_id=#{DB.quote(s.to_s)}" )
	end

	def CorpList.explain_limit( sku, user )
	    res=DB.instance.single_row("select only_state, max_qty, interval from corp_list_collection,sku_collection where collection_id=sku_collection.id and corp_id=#{user.corp_acct.db_pk} and sku_collection.sku_id = #{sku.db_pk}")
	    if res
		return Info.new( res[0],res[1],res[2] )
	    else
		return nil
	    end
	end

	def read_refs
	    @refs = Array.new
	    sql=<<-EOS
	    select
	     sku_collection.id,sku_collection.item_id,sku_collection.qty,sku_collection.extra_info,sku_collection.present_order,sku_collection.category_id,sku_collection.sku_id,
	     sku.code, sku.descrip, sku.um, sku.price1, sku.level1, sku.price2, sku.level2, sku.price3, sku.level3,
	     sku.price4, sku.level4, sku.price5, sku.level5, sku.price6, sku.level6,
	     item.title, item.short_descrip,
	     web_file.location, web_file.height, web_file.width, web_file.descrip,
	     #{TABLE}.only_state,#{TABLE}.max_qty,#{TABLE}.interval,item.drawer_id,
	     sku.category
             from
	      #{TABLE}
	      left outer join sku_collection on ( #{TABLE}.collection_id = sku_collection.id )
              left outer join sku on ( sku.id = sku_collection.sku_id )
	      left outer join item on ( item.id = sku_collection.item_id )
	      left outer join item_file inner join web_file on ( web_file.file_type = 2 and web_file.id=item_file.web_file ) on ( item_file.item = sku_collection.item_id )
             where
              corp_list_collection.corp_id = #{DB.quote( @ticket.to_s )} order by sku_collection.present_order asc
             EOS

	    res = DB.instance.exec( sql )
	    res.each do | row |
		file=nil
		if row[24]
		    file=LightWeightWebFile.new( row[24], row[25].to_i,row[26].to_i,row[27])
		end
		sku=LightWeightSKU.new( row[6].to_i, row[7], row[8],row[9],row[ 10...21 ] )
		item = LightWeightItem.new( row[1].to_i, row[22],row[23],file,row[31].to_i )
		category = LightWeightCategory.new( row[5].to_i,row[32],nil,nil )
		h=Util.DB2Hash( res, row[0...10] )
		h['id']=row[0].to_i

		sr=SkuRef.load( h, sku,item,category )

		sr.extra=Info.new( row[28], row[29].to_i, row[30].to_i )

		@refs.push( sr )

	    end
	end

    end


end # module INV

end # module NAS
