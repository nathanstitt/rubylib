require 'test/unit'
require 'nas/user/role'
require 'nas/customer'

class Role_test < Test::Unit::TestCase


    def setup
	clear
    end


    def teardown
	clear
    end


    def clear
	NAS::DB.instance.exec('delete from users')
	NAS::DB.instance.exec("insert into users (id,email,login,password,customer_id) values (1,'foo@here.com','nas','$1$YVLI8WRS$ncMLcRpp0q9ysRXq2QuS11'," + NAS::Customer.find('ABBOTT').db_pk.to_s + ')')
	NAS::DB.instance.exec('delete from roles where id>7')
    end

    def test_role
	r = NAS::User::Role.new( Hash[ 'name','foo','description','a foo foo birdy' ] )
    end


    def test_users_roles
	u = NAS::User.load( 1 )
	assert_equal( 0, u.roles.length )

	r = NAS::User::Role.new( Hash[ 'name','foo','description','a foo foo birdy' ] )
	u.add_role( r )

	u2 = NAS::User.load( 1 )
	assert_equal( 1, u2.roles.length )
	u.rm_role( r )
	u3 = NAS::User.load( 1 )
	assert_equal( 0, u3.roles.length )
    end
   

end
