require 'nas/dbtables/dbtables'

module NAS
module INV

class WebOrderMsgs <  DBTables::WebOrderMsgs

    def WebOrderMsgs.get( name )
	return DBTables::WebOrderMsgs.find_one_matching( 'name' => name )
    end
 
    def WebOrderMsgs.save( name,message )
	msg=WebOrderMsgs.get( name )
	if msg
	    msg.message=message
	else
	    msg=DBTables::WebOrderMsgs.new( Hash['name'=>name, 'message'=>message ] )
	end
	return msg
    end

end


end
end
