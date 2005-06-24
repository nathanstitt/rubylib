
require 'nas/db'

module NAS

module Log
def Log::add( type, msg )
    NAS::DB.instance.exec( "insert into general_log ( type,message ) values ( #{DB.quote(type)},#{DB.quote(msg)} )" )
end

end

end # NAS
