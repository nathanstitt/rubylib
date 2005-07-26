require 'nas/payment'
require 'nas/dbtables/dbtables'


module NAS

class Payment

class CreditCard <  DBTables::CreditCards

    attr_accessor :authorization

    def initialize(var)
	super(var)
	if self.year.size > 2
	    self.year=self.year[ self.year.size-2, 2 ]
	end
    end

    def number
	card_num
    end

    def authorization_address
	return self.address1
    end

    def address
	ret="#{name}\n#{address1}\n"
	ret += "#{address2}\n" if address2 && address2.size > 1 # for some reason this gets a solidary space quite a bit
	ret += "#{city} #{state}, #{zip}"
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

    def CreditCard.isAllowedType(num)
	( num=~/^4(.{12}|.{15})$/ || num=~/^5[1-5].{14}$/ || num=~/^3[47].{13}$/ )
    end

    def type
        # Get card type based on prefix and length of card number
	num=self.card_num
	if num=~/^4(.{12}|.{15})$/
            return 'Visa'
	elsif num=~/^5[1-5].{14}$/
            return 'Mastercard'
	elsif num=~/^3[47].{13}$/
            return 'American Express'
	elsif num=~/^3(0[0-5].{11}|[68].{12})$/
            return 'Diners Club/Carte Blanche';
	elsif num=~/^6011.{12}$/
            return 'Discover Card'
	elsif num=~/^(3.{15}|(2131|1800).{11})$/
            return 'JCB'
	else
	    return 'Unknown'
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
