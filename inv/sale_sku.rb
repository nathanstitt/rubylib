require 'db'
require 'inv/sku'

module INV

class SaleSKU
    DB_TABLE = 'sale_skus'

    attr_accessor :code, :descrip, :um, :price, :qty, :discount

    def SaleSKU.fields
	'( sale_id, code,descrip, um, price, qty, discount )'
    end

    def initialize( *var )
	if ! var.empty?
	    val = var.first
	    if val.is_a?( INV::SKU ) || val.is_a?( INV::SaleSKU )
		@code    = val.code
		@descrip = val.descrip
		@um      = val.um
		@price   = val.price( POSSetting.customer )
		@qty     = val.qty
		@discount= 0
	    else
		@stored = true
		@sale_id = val[ 0 ].to_i
		@code    = val[ 2 ]
		@descrip = val[ 3 ]
		@um      = val[ 4 ]
		@price   = val[ 5 ].to_f
		@qty     = val[ 6 ].to_i
		@discount= val[ 7 ].to_f
	    end
	else
	    @descrip = ""
	    @um = ""
	    @code = ""
	    @price = 0.00
	    @discount = 0.00
	    @qty = 0
	    @sale_id = 0
	end
    end

    def subtotal
	qty * price
    end
    
    def sku
	INV::SKU.new( @sku_id )
    end

    def sale
	INV::Sale( @sale_id )
    end




end


end
