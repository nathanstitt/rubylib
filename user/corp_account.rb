require 'nas/db/row'
require 'nas/user.rb'

module NAS

class User

class CorpAccount


    DB_TABLE = 'corp_accounts'
    DB_SEQ = 'corp_accounts_seq'
    DB_FIELDS = Array[ 'id','name' ]
    include DB::Row

    def initialize( var )
	initialize_vars( var )
    end



    def admins
	ret = Array.new
	res =  DB.instance.exec( 'select users.id from users,corp_account_admins where users.id = corp_account_admins.user_id and corp_account_admins.corp_id  = ' << db_pk.to_s )
	res.each do | tuple |
	    ret.push( User.new( tuple.first ) )
	end
	ret
    end

    def CorpAccount.all
        ret = Array.new
        res = DB.instance.exec( 'select ' << fields << ' from ' << DB_TABLE )
	res.each do | tuple |
	    ret.push( CorpAccount.new( Util.DB2Hash( res, tuple ) ) )
	end
        ret
    end


end # class CorpAccount

end # class User

end # module NAS
