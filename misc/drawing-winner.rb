require 'stringio'

require 'nas/db'
require 'nas/db/row'
require 'nas/image_size'
require 'nas/file'
require 'nas/dbtables/dbtables'
require 'nas/rmail'

module NAS

module MISC

class DrawingWinner


    def initialize

	res = DB.instance.exec( "SELECT min(id),max(id) from drawing where entered_on > now() - '1 month'::interval" )
	min=res.getvalue( 0, 0 ).to_i
	max=res.getvalue( 0, 1 ).to_i
	winning_id=rand( max-min ) + min
	res = DB.instance.exec( "select * from drawing where id = #{winning_id}" )
puts "select * from drawing where id = #{winning_id}"
	raise "Unable to select winner id #: #{winning_id}" if res.nil?
	@winner=DBTables::Drawing.new( Util.DB2Hash( res, res[0] ) )
	@month=(Time.now-2592000).strftime('%B')
    end
 
    def mark
	@winner.winner=true
    end

    def email
	
	msg=RMail::Message.new
	msg.header.from='Alliance Medical <customercare@allmed.net>'
	msg.header.subject="You've won a $50.00 Gift Certificate!"
	msg.header.to="#{@winner.name} <#{@winner.email}>"
	a=RMail::Message.new
	a.body=<<EOM

Congratulations, #{@winner.name}\!

You have been selected as the winner of
the $50.00 gift certificate from 
Alliance Medical for the month of #{@month}.

You had given us the below name and address:
#{@winner.name}
#{@winner.address}
#{@winner.city} #{@winner.state}, #{@winner.zip}

If this is not correct, please let us know so
we can contact you.

You should be contacted within the next few days
by our Customer Service department with your
gift certificate.  If you are not, please contact
us by email at holiday@allmed.net or phone
at (888) 633-6908 to claim your gift certificate.

Thanks for visiting our site and signing up for our drawing,
Holly Sample,
Web Services Manager
Alliance Medical
EOM
	msg.add_part(a)

	smtp = Net::SMTP.start('192.168.1.1',25 ) do | smtp |
	    smtp.send_message( msg.to_s, 'customercare@allmed.net', @winner.email )
	    smtp.send_message( msg.to_s, 'customercare@allmed.net', ['holiday@allmed.net','customercare@allmed.net'] )
	end

	self.mark
    end

end

end # module MISC

end # module NAS


if __FILE__ == $0

    d=NAS::MISC::DrawingWinner.new
    d.email
end
