require 'nas/db/row'
require 'nas/user.rb'

module NAS

class Customer < DBTables::Users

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
	res =  DB.instance.exec( 'select corp_account_admins.user_id from corp_account_admins where corp_account_admins.corp_id  = ' << db_pk.to_s )
	res.each do | tuple |
	    ret.push( User.load( tuple.first ) )
	end
	ret
    end


    def members
	ret = Array.new
	res =  DB.instance.exec( 'select corp_users.user_id from corp_users where corp_users.corp_id  = ' << db_pk.to_s )
	res.each do | tuple |
	    ret.push( User.load( tuple.first ) )
	end
	ret
    end

    def destroy
	if admins.empty? && members.empty?
	    DB.instance.exec( 'delete from corp_accounts where id  = ' << db_pk.to_s )
	else
	   raise "Unable to delete #{name} while having Users or Admins"
	end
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
