require 'nas/dbtables/dbtables'

module NAS
module INV

class WebOrderCategory <  DBTables::WebOrderCategory

    NEW_ORDER_CATEGORY_ID=1
    COMPLETED_CATEGORY_ID=2
    CREDIT_HOLD_CATEGORY_ID=3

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

    def WebOrderCategory::default
	WebOrderCategory.new( Array[ 1, 'New Orders' ] )
    end

    def WebOrderCategory::Completed
	WebOrderCategory.new( Array[ 2, 'Completed' ] )
    end

    def WebOrderCategory::CreditHold
	WebOrderCategory.new( Array[ 3, 'Credit Hold' ] )
    end

end


end
end
