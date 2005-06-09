require 'nas/rmail'
require 'net/smtp'

module NAS

module Util

class Email

    attr_accessor :body, :subject, :cc

    def initialize( from, to, subject=NAS::LocalConfig::LOCATION_NAME )
	@from=from
	@to=to
	@subject=subject
	@attachments=Array.new
    end

    def add_attachment( attach, type )
	@attachments.push( Array[attach, type ] )
    end
    
    def sendHTML
	msg=RMail::Message.new
	msg.header.from=@from
	msg.header.to=@to
	msg.header.cc=@cc if @cc
	msg.header.subject=@subject
	a=RMail::Message.new
	a.header.add('Content-Type', 'text/html')
	
	a.body=<<-EOM
		<!DOCTYPE HTML PUBLIC "-//W3C//DTD HTML 4.01 Transitional//EN" "http://www.w3.org/TR/html4/loose.dtd">
		    <html>
		    <head>
		    <style text="text/css">
		       tr.title { background-color: #a7aeb8; text-align: right; font-weight: bold;  border-color : #a49cb7;
			   border-style :  solid;  border-width : 2px;  border: solid thin black; }
		       th {  background-color: #a7aeb8;  text-align: center;  font-weight: bold;  border-color : #a49cb7;
			border-style :  solid;  border-width : 2px;  border: solid thin black; }
		       body {  font-family: Verdana, Arial, Helvetica, sans-serif;  font-size: 9pt;  font-weight: normal;  color: #03003f; }
	            </style>
		    <title>#{@subject}</title>
		</head>
		<body>
		#{@body}
		</body></html>
	EOM
	msg.add_part(a)
	@attachments.each do | attach, type |
	    b=RMail::Message.new
	    b.header.add( 'Content-Type', type )
	    b.header.add( 'Content-Disposition', 'attachment' )
	    b.body=attach
	    msg.add_part(b)
	end
	smtp = Net::SMTP.start( NAS::LocalConfig::SMTP_SERVER,25 ) do | smtp |
            if @cc
                to=[ @to ].concat @cc
            else
                to=@to
            end
	    smtp.send_message( msg.to_s, @from, to )
      
	end
    end
    

end # EMail

end # Util

end # NAS
