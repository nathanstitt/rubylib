require 'test/unit'
require 'user/role'

class Role_test < Test::Unit::TestCase


    def setup
	clear
    end


    def teardown
	clear
    end


    def clear
	DB.instance.exec('delete from users')
	DB.instance.exec("insert into users (id,login,password) values (1,'nas','$1$YVLI8WRS$ncMLcRpp0q9ysRXq2QuS11')")
	DB.instance.exec('delete from roles')
    end

    def test_role

	r = User::Role.new( Hash[ 'name','foo','description','a foo foo birdy' ] )

    end


    def test_users_roles
	u = User.new( 1 )
	assert_equal( 0, u.roles.length )

	r = User::Role.new( Hash[ 'name','foo','description','a foo foo birdy' ] )
	r.add_user( u )

	u2 = User.new( 1 )
	assert_equal( 1, u2.roles.length )
	r.rm_user( u2 )
	u3 = User.new( 1 )
	assert_equal( 0, u3.roles.length )
    end
   

end
