

module INV

class SalesSummary



    def initialize( sales )
	@sales = sales
    end


    def add_sale( sale )
	@sales.push(sale)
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



end


end
