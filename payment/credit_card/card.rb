module NAS

class Payment

module CreditCard

class Card

    DB_TABLE = 'credit_cards'
    DB_SEQ = 'credit_cards_seq'
    DB_FIELDS = Array[ 'id','name','address1','address2','city','state','zip','card_num','ccv','mon','year','via','comments']

    attr_accessor :authorization

    include DB::Row

    def polite_number
	card_num[0..4] + '............' + card_num[ (card_num.size-4)..(card_num.size) ]
    end

    def initialize( var )
	initialize_vars( var )
    end

    def number
	@card_num
    end

    def Card.with_sono( sono )
	res=DB.instance.exec( "select cc_authorizations.id,#{Card.fields} from #{DB_TABLE}, cc_authorizations where cc_authorizations.card_id = credit_cards.id and cc_authorizations.sono=#{DB.quote(sono)} order by credit_cards.id desc" )
	res.each do| row |
	    card=Card.new( Util.DB2Hash( res, row ) )
	    card.authorization=Authorization.new( row[0] )
	    yield card
	end
    end

    def Card.find_card( first, last )
	res=DB.instance.exec( "select cc_authorizations.id,#{Card.fields} from #{DB_TABLE}, cc_authorizations where cc_authorizations.card_id = credit_cards.id and credit_cards.card_num like '#{first}%#{last}'" )
	res.each do| row |
	    card=Card.new( Util.DB2Hash( res, row ) )
	    card.authorization=Authorization.new( row[0] )
	    yield card
	end
    end

end

end # module CreditCard

end # module Payment

end # module NAS
