require 'nas/payment'
require 'nas/dbtables/dbtables'


module NAS

class Payment

class CreditCard <  DBTables::CreditCards

    attr_accessor :authorization

    def initialize(var)
	super(var)
    end

    def number
	card_num
    end

    def address
	ret=address1
	ret += "\n" + address2 if address2 && ! address2.empty?
	return ret
    end

    def polite_number
	if card_num && card_num.size > 4
	    card_num[0..3] + '............' + card_num[ (card_num.size-4)..(card_num.size) ]
	else
	    ''
	end
    end

    def country
	'US'
    end

    def type
	if card_num=~/^4/
	    return 'Visa'
	elsif card_num=~/^(34|37)/
	    return 'American Express'
	elsif card_num[ 0..3 ].to_i >= 51 && card_num[ 0..3 ].to_i <= 55 && card_num.size == 16
	    return 'Master Card'
	elsif card_num =~ /^(2131|1800|3)/
	    return 'JCB'
	elsif card_num =~ /^(2014|2149)/
	    return 'EnRoute'
	elsif card_num =~ /^6011/
	    return 'Discover'
	elsif card_num =~ /^38/
	    return 'Carte Blanche'
	elsif ( card_num[ 0..4 ].to_i >= 300 && card_num[ 0..4 ].to_i <= 305 ) || card_num[0..3] == '36'
	    return 'Diners Club'
	else
	    return 'Unknown (Invalid?)'
	end
    end

    def CreditCard.with_sono( sono )
	res=DB.instance.exec( "select cc_authorizations.id,#{CreditCard.fields} from #{CreditCard.table}, cc_authorizations where cc_authorizations.card_id = credit_cards.id and cc_authorizations.sono=#{DB.quote(sono)} order by credit_cards.id desc" )
	res.each do| row |
	    card=CreditCard.new( Util.DB2Hash( res, row ) )
	    card.authorization=Authorization.new( row[0] )
	    yield card
	end
    end

    def CreditCard.find_card( first, last )
	res=DB.instance.exec( "select cc_authorizations.id,#{CreditCard.fields} from #{CreditCard.table}, cc_authorizations where cc_authorizations.card_id = credit_cards.id and credit_cards.card_num like '#{first}%#{last}'" )
	res.each do| row |
	    card=CreditCard.new( Util.DB2Hash( res, row ) )
	    card.authorization=Authorization.new( row[0] )
	    yield card
	end
    end

end



end

end
