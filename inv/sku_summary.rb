

module INV

class SKUSummary


    def initialize( skus )
	@skus = skus
    end

    def add_sku( sku )
	@skus.push(sku)
    end

    def total
	total = 0.0
	for sku in @skus
	    total += sku.total
	end
	total
    end

    def subtotal
	total - tax
    end

    def tax
	total = 0.0
	for sku in @skus
	    total += sku.tax
	end
	total
    end

end

end
