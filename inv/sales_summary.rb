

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

    def total_amount
	total = 0.0
	for sale in @sales
	    total += sale.total
	end
	total
    end

    def formated_total_amount
	sprintf('%0.2f',total_amount)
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
	    total += sale.total if sale.payment.payment_method.is_a? type
	end
	total
    end


    def formated_amount_of_type( type )
	sprintf( '%0.2f', amount_of_type( type ) )
    end
end


end
