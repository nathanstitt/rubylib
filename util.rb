require 'net/smtp'
require 'nas/local_config'

module NAS

module Util

    def Util.MoveCollection( collection,obj,up )
	previous = nil
	if up
	    col = collection
	else
	    col = collection.reverse
	end

	for is in col
	    if obj == is
		if previous
		    order=is.present_order
		    order += 1 if order == previous.present_order
		    is.present_order = previous.present_order
		    previous.present_order=order
		end
		break
	    end
	    previous=is
	end
    end

    def Util.DB2Hash( res, tup, h = Hash.new )
	i = 0
	tup.each do | field |
	    if ! field
		h[ res.fieldname( i ) ] = nil
	    else
		h[ res.fieldname( i ) ] = DB.convert( res.type( i ), field, res.fieldname( i ) )
	    end
	    i += 1
	end
	h
    end
    
    def Util.CGI_Hash_Creator( type, cgi )
	ret=Hash.new
	for method in type::DB_FIELDS
	    if ( cgi.has_key? method ) && ( ! cgi[ method ].first.empty? )
		ret[ method ] = cgi[ method ].first
	    end
	end
        ret
    end

    def Util.CGI_Saver( obj, cgi )
	for method in obj.class::DB_FIELDS
	    if cgi.has_key? method
		val = cgi[ method ].first
		val = cgi[ method ].first.read if val.is_a? StringIO
		obj.send( method + '=',  val ) if obj.send( method ).to_s != val
	    end
	end
    end

    def Util.fields( flds )
	s=String.new
	first = true
	for field in flds
	    if first
		first = false
	    else
		s << ','
	    end
	    s << field
	end
	s
    end


    def Util.sendmail( to, subj, msg, from=NAS::LocalConfig::ADMIN_EMAIL )
	smtp = Net::SMTP.start( NAS::LocalConfig::SMTP_SERVER,25 ) do | smtp |
	    smtp.send_message("Subject: #{subj}\r\n\r\n" + msg, from, to)
	end
    end
	
    def Util.englishify(collection)
	size=collection.size-1
	cur=0
	ret=''
	collection.each do | el |
	    if cur==0
		ret+=el.to_s
	    elsif cur==size
		if cur == 1
		    ret += ' and ' + el.to_s
		else
		    ret += ', and ' + el.to_s
		end
	    else
		ret += ', ' + el.to_s
	    end
	    cur+=1
	end	
	ret
    end


    
end

    module Bool
	def Bool.to_s( var )
	    if var
		'Yes'
	    else
		'No'
	    end
	end
    end

end # module NAS
