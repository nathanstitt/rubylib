require 'nas/db/row'
require 'nas/user.rb'

module NAS

class User

class Role


    DB_TABLE = 'roles'
    DB_SEQ = 'roles_seq'
    DB_FIELDS = Array[ 'id','name','description' ]
    include DB::Row

    def initialize( var )
	initialize_vars( var )
    end

    def users_having
	ret = Array.new
	res =  DB.instance.exec( 'select ' << USER.fields << ' from users,users_roles where users.id = users_roles.user_id and users_roles.role_id  = ' << db_pk.to_s )
	res.each do | tuple |
	    ret.push( User.new( Util.DB2Hash( res, tuple ) ) )
	end
	ret
    end

    def Role.get( user )
	ret = Array.new
	res = DB.instance.exec( 'select ' << fields << ' from roles,users_roles where roles.id = users_roles.role_id and users_roles.user_id = ' << user.db_pk.to_s );
	res.each do | tuple |
	    ret.push( Role.new( Util.DB2Hash( res, tuple ) ) )
	end
	ret
    end

    def Role.all
        ret = Array.new
        res = DB.instance.exec( 'select ' << fields << ' from roles' )
	res.each do | tuple |
	    ret.push( Role.new( Util.DB2Hash( res, tuple ) ) )
	end
        ret
    end

    # various default administration roles
    MASTER_MODIFY   = Role.new( 1 )
    ITEM_MODIFY     = Role.new( 2 )
    SKU_MODIFY      = Role.new( 3 )
    CATEGORY_MODIFY = Role.new( 4 )
    ATTR_MODIFY     = Role.new( 5 )
    USER_MODIFY     = Role.new( 6 )
    SKU_CREATE      = Role.new( 7 )
    CORP_MASTER     = Role.new( 8 )

end # class roles

end # class User

end # module NAS
