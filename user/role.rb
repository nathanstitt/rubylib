require 'db/row'
require 'user.rb'

class User

class Role

    DB_TABLE = 'roles'
    DB_SEQ = 'roles_seq'
    DB_FIELDS = Array[ 'id','name','description' ]
    include DB::Row

    def initialize( var )
	initialize_vars( var )
    end


    def add_user( usr )
	DB.instance.exec( 'insert into users_roles (user_id, role_id ) values ( ' << usr.db_pk.to_s << ',' << db_pk.to_s << ')' )
    end

    def rm_user( usr )
	DB.instance.exec( 'delete from users_roles where user_id = ' << usr.db_pk.to_s << ' and role_id = ' << db_pk.to_s )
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
	ret = Hash.new
	res = DB.instance.exec( 'select ' << fields << ' from roles,users_roles where roles.id = users_roles.role_id and users_roles.user_id = ' << user.db_pk.to_s );
	res.each do | tuple |
	    ret[ tuple.first.to_i ] = Role.new( Util.DB2Hash( res, tuple ) )
	end
	ret
    end

    def Role.all


    end

end # class roles

end # class User
