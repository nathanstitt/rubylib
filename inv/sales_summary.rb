
module NAS

module INV

class SalesSummary

    def initialize( sales )
	@sales = sales
    end


    def add_sale( sale )
	@sales.push(sale)
    end

    def returns_total
	total = Money.new
	for sale in @sales
	    total += sale.amount_returned
	end
	total
    end


    def subtotal
	total = Money.new
	for sale in @sales
	    total += sale.subtotal
	end
	total
    end

    def total
	subtotal + tax_collected
    end

    def tax_collected
	tax = Money.new
	for sale in @sales
	    tax += sale.tax
	end
	tax
    end

    def amount_of_type( type )
	total = Money.new
	for sale in @sales
	    for payment in sale.payments
		total += payment.total if payment.payment_method.is_a? type
	    end
	end
	total
    end

end


end # module INV

end # module NAS
