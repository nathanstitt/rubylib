require 'nas/dbtables/dbtables'

module NAS

module INV

class DiscountCode < DBTables::DiscountCode

    def initialize( var )
	super( var )
    end

    def to_s
	code
    end

    def uses
	if ! @uses
	    @uses=DBTables::DiscountCodeUse.matching( Hash['code_id'=>pk] )
	end
	@uses
    end

    def formatted_amount
	if percent_of
	    "#{amount}%"
	else
	    Money.new( amount ).pretty_s
	end
    end

    def start_date
	if self.begin_date
	    self.begin_date.to_s
	else
	    'Immediatly'
	end
    end

    def stop_date
	if self.end_date
	    self.end_date.to_s
	else
	    'Never'
	end
    end

    def make_old
	self.end_date=Time.now
    end

    def one_time?
	one_time
    end

    def used?
	! uses.empty?
    end

    def valid?
	now=Time.now
	if  ( begin_date && begin_date > now ) || ( end_date && end_date < now ) || ( one_time && used? )
	    return false
	else
	    return true
	end
    end

    def calculate( order, user )
	if self.percent_of
	    return order.subtotal(user).discount( amount.to_i )
	else
	    return Money.new( order.subtotal(user) - Money.new( amount ) )
	end
    end

    def destroy
	DB.instance.exec("delete from discount_code where id = #{db_pk}")
    end
    def DiscountCode.find( code )
	mat=DiscountCode.matching( Hash['code'=>code] )
	if mat.empty?
	    return nil
	else
	    return mat.first
	end
    end

    def DiscountCode.currently_valid
	DiscountCode.matching_sql( "( end_date is null or end_date > now() ) and ( begin_date is null or begin_date < now() ) and ( one_time = 'f' or ( select count(*) from discount_code_use where code_id=discount_code.id ) = 0 )" ){ | dc | yield dc }
    end

    def DiscountCode.create( code, percent, amount, one_time, start=nil, stop=nil )
	DiscountCode.new( Hash['code'=>code,'percent_of'=>percent, 'amount'=>amount.to_s, 'one_time'=>one_time,'begin_date'=>start,'end_date'=>stop ] )
    end


    

end

end # module INV

end # module NAS



