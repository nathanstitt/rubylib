require 'nas/inv/sale'

module NAS

module INV

class PendingSale

    def initialize( tax )
	@skus = Array.new
	@tax_rate=tax
	@stored = false
    end

    def add_sku( sku )
	@skus.push(  INV::SaleSKU.new( self, sku )  )
    end

    def subtotal
	tot = Money.new
	for s in @skus
	    tot += s.total
	end
	tot
    end


    def tax
	tot = Money.new
	for s in @skus
	    tot += s.tax
	end
	tot
    end

    def empty?
	@skus.empty?
    end

    def record( customer, payments )

	return nil if @skus.empty?

	throw 'Order already stored' if @stored

	@stored = true
	sale = ::NAS::INV::Sale.new( Hash[
				   'customer_id' => customer.db_pk,
				   'subtotal' => subtotal,
				   'tax' => tax,
				   'occured' => Time.new,
			       ] )

	for payment in payments
	    payment.sale_id = sale.db_pk
	end

	for sku in @skus
	    sku.record( sale )
	end

	sale
    end

    def total
	subtotal+tax
    end

 
    def skus
	@skus
    end


    def clear
	@skus.clear
    end

end

end # module INV

end # module NAS

