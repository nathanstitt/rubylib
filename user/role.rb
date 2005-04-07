require 'nas/db/row'
require 'nas/user.rb'

module NAS

class User <  Customer

class Role

    DB_TABLE = 'roles'
    DB_SEQ = 'roles_seq'
    DB_FIELDS = Array[ 'id','name','description' ]
    include DB::Row

    def initialize( var )
	initialize_vars( var )
    end

    def <=>( a )
	db_pk <=> a.db_pk
    end

    def users_having
	ret = Array.new
	res =  DB.instance.exec( 'select users_roles.user_id from users_roles where users_roles.role_id  = ' << db_pk.to_s )
	res.each do | tuple |
	    ret.push( User.load( tuple.first ) )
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

    def to_s
	@name
    end

    # various default administration roles
    MASTER_MODIFY   = Role.new( 1 )
    ITEM_MODIFY     = Role.new( 2 )
    SKU_MODIFY      = Role.new( 3 )
    CATEGORY_MODIFY = Role.new( 4 )
    ATTR_MODIFY     = Role.new( 5 )
    USER_MODIFY     = Role.new( 6 )
    USER_CREATE     = Role.new( 7 )
    USER_ROLES      = Role.new( 8 )
    SKU_CREATE      = Role.new( 9 )
    CORP_MASTER     = Role.new( 10 )
    MANAGE_DISCOUNT_CODES     = Role.new( 11 )
    MARK_DISCOUNT_CODES       = Role.new( 12 )
    CUSTOM_DISCOUNT_CODES     = Role.new( 13 )
    LITATURE_REQ  = Role.new( 14 )
    ORDER_PROC    = Role.new( 15 )
    CHARGE_CARDS  = Role.new( 16 )
    BOND_JAMES    = Role.new( 17 )
    DB_GUTS       = Role.new( 18 )

end # class roles

end # class User

end # module NAS
