require 'nas/address'
require 'nas/dbtables/dbtables'

module NAS
module INV

class WebOrderSku <  DBTables::WebOrderSku

    def initialize( var )
	super( var )
    end

    def total_price
	price*qty
    end

    def htmlized_description
	ret=''
	self.descrip.each_line{ | line |
	    if ! ret.empty?
		ret << '<div class="skuXinfo">' << line << '</div>'
	    else
		ret << line
		end
	}
	ret
    end
end


end
end
