module NAS

module INV

class SKUSummary


    def initialize( skus )
	@skus = skus
    end

    def add_sku( sku )
	@skus.push(sku)
    end

    def total
	total = Money.new
	for sku in @skus
	    total += sku.total
	end
	total
    end

    def subtotal
	total - tax
    end

    def tax
	total = Money.new
	for sku in @skus
	    total += sku.tax
	end
	total
    end

end

end # module INV

end # module NAS

