require 'nas/dbtables/dbtables'

module NAS
module INV

class WebOrderCategory <  DBTables::WebOrderCategory

    NEW_ORDER_CATEGORY_ID=1

    def initialize( var )
	super( var )
    end

    def WebOrderCategory::Default
	WebOrderCategory.new( Array[ 1, 'New Orders' ] )
    end

end


end
end
