module NAS

class Payment

module CreditCard

class Card

    DB_TABLE = 'credit_cards'
    DB_SEQ = 'credit_cards_seq'
    DB_FIELDS = Array[ 'id','name','address1','address2','city','state','zip','card_num','ccv','mon','year','via','comments']

    attr_accessor :status, :allmed_approved, :processor_approved

    include DB::Row

    def initialize( var )
	initialize_vars( var )
    end

    def number
	@card_num
    end

    def Card.with_sono( sono )
	res=DB.instance.exec( "select cc_authorizations.status,cc_authorizations.allmed_approved,cc_authorizations.processor_approved,#{Card.fields} from #{DB_TABLE}, cc_authorizations where cc_authorizations.card_id = credit_cards.id and cc_authorizations.sono=#{DB.quote(sono)} order by credit_cards.id desc" )
	res.each do| row |
	    card=Card.new( Util.DB2Hash( res, row ) )
	    card.status            =DB.convert( DB::BOOL_OID, row[0] )
	    card.allmed_approved   =DB.convert( DB::BOOL_OID, row[1] )
	    card.processor_approved=DB.convert( DB::BOOL_OID, row[2] )
	    yield card
	end
    end

end

end # module CreditCard

end # module Payment

end # module NAS
