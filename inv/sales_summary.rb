

module INV

class SalesSummary



    def initialize( sales )
	@sales = sales
    end


    def add_sale( sale )
	@sales.push(sale)
    end

    def returns_total
	total = 0.0
	for sale in @sales
	    total += sale.amount_returned
	end
	total
    end

    def formated_returns_total
	sprintf('%0.2f',returns_total )
    end

    def subtotal
	total = 0.0
	for sale in @sales
	    total += sale.subtotal
	end
	total
    end

    def formated_subtotal
	sprintf('%0.2f',subtotal)
    end

    def total
	total = 0.0
	for sale in @sales
	    total += sale.total
	end
	total
    end

    def formated_total
	sprintf('%0.2f',total)
    end

    def tax_collected
	tax = 0.0
	for sale in @sales
	    tax += sale.tax
	end
	tax
    end

    def formated_tax_collected
	sprintf('%0.2f',tax_collected)
    end

    def amount_of_type( type )
	total = 0.0
	for sale in @sales
	    for payment in sale.payments
		total += payment.amtreceived if payment.payment_method.is_a? type
	    end
	end
	total
    end


    def formated_amount_of_type( type )
	sprintf( '%0.2f', amount_of_type( type ) )
    end
end


end
