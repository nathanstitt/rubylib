
module NAS

module INV

    class ShippingCharges

	attr_accessor :shipping, :handling, :tax

	def initialize( user, amount )
	    @shipping=Money.new
	    @handling=Money.new
	    @tax=Money.new
	    @call=false

	    if user.customer? 
		if  user.customer.reseller?
		    set_shipping( amount )
		end

	    elsif user.customer.has_payment_terms?
		@handling=5 if amount > 75
	    else
		set_shipping(amount)
	    end
	end

	def should_call?
	    @call
	end


	private
	def set_shipping(amount)
	    if ( amount < 25 )
		@shipping=Money.new(4.75);
	    elsif (amount < 50)
		@shipping=Money.new(6.75);
	    elsif  (amount < 100)
		@shipping=Money.new(8.75);
	    elsif  (amount < 150)
		@shipping=Money.new(10.75);
	    elsif  (amount < 200)
		@shipping=Money.new(12.75);
	    elsif  (amount < 250)
		@shipping=Money.new(14.75);
	    elsif  (amount < 300)
		@shipping=Money.new(16.75);
	    elsif  (amount < 350)
		@shipping=Money.new(18.75);
	    elsif  (amount < 400)
		@shipping=Money.new(20.75);
	    elsif  (amount < 500)
		@shipping=Money.new(22.75);
	    elsif  (amount < 750)
		@shipping=Money.new(24.75);
	    elsif  (amount < 1000)
		@shipping=Money.new(amount*0.02);
	    else 
		@call=true;
	    end
	end

end


end


end


