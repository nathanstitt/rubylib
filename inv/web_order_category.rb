require 'nas/dbtables/dbtables'

module NAS
module INV

class WebOrderCategory <  DBTables::WebOrderCategory

    NEW_ORDER_CATEGORY_ID=1
    COMPLETED_CATEGORY_ID=2

    def initialize( var )
	super( var )
    end

    def num_items
	if ! @num_items
	    @num_items=DB.instance.singleval( "select count(*) from web_order where category_id = #{db_pk}" ).to_i
	end
	@num_items
    end

    def completed?
	COMPLETED_CATEGORY_ID == db_pk
    end

    def is_default?
	NEW_ORDER_CATEGORY_ID == db_pk
    end

    def WebOrderCategory::Default
	WebOrderCategory.new( Array[ 1, 'New Orders' ] )
    end

end


end
end
