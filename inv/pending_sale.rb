require 'inv/sale'

module INV

class PendingSale

    def initialize( tax )
	@skus = Array.new
	@tax_rate=tax
	@stored = false
    end

    def add_sku( sku )
	@skus.push(  sku  )
    end

    def formated_subtotal
	sprintf( "%0.2f",subtotal)
    end

    def subtotal
	
	tot = 0.0
	for s in @skus
	    tot += s.subtotal
	end
	tot
    end
    
    def tax_rate=( tr )
	@tax_rate=tr
    end

    def formated_tax
	sprintf( "%0.2f",tax )
    end

    def tax
	subtotal * @tax_rate
    end

    def empty?
	@skus.empty?
    end

    def record( customer, payment )

	return nil if @skus.empty?

	throw 'Order already stored' if @stored
	@stored = true
	sale = ::INV::Sale.new( Hash[
	    'customer_id' => customer.db_pk,
	    'payment_id' => payment.db_pk,
	    'subtotal' => subtotal,
	    'tax' => tax,
	] )

	for sku in @skus
	    sql = 'insert into sale_skus ' + SaleSKU.fields + ' values ( ' +
		sale.db_pk.to_s + ',' + 
		DB.quote( sku.code ) + ',' + 
		DB.quote( sku.descrip ) + ',' + 
		DB.quote( sku.um ) + ',' +
		sku.price.to_s + ',' +
		sku.qty.to_s + ',' +
		sku.discount.to_s + ')'
	    DB.instance.exec( sql )
	end
	sale
    end

    def total
	subtotal+tax
    end

    def formated_total
	sprintf( "%0.2f",total )
    end
    
    def skus
	@skus
    end


    def clear
	@skus.clear
    end

end

end
