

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

    def formated_total
	sprintf('%0.2f',total)
    end

    def subtotal
	total - tax
    end

    def formated_subtotal
	sprintf('%0.2f',subtotal)
    end

    def tax
	total = 0.0
	for sku in @skus
	    total += sku.tax
	end
	total
    end

    def formated_tax
	sprintf('%0.2f',tax)
    end

end

end
