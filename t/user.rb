require 'test/unit'
require 'user'

class USER_test < Test::Unit::TestCase


    def setup
	clear
    end


    def teardown
	clear
    end


    def clear
	DB.instance.exec('delete from users')
	DB.instance.exec("insert into users (id,login,password) values (1,'nas','OVM7upGW4zDe')") # passwd == foo
	DB.instance.exec('delete from roles')
    end

    def test_user
	u = User.new( 1 )
	assert_equal( 1, u.db_pk )
	

    end


    def test_users_roles
	u = User.new( 1 )
	assert_equal( 0, u.roles.length )

	r = User::Role.new( Hash[ 'name','foo','description','a foo foo birdy' ] )
	r.add_user( u )
	u2 = User.new( 1 )
	assert_equal( 1, u2.roles.length )

    end



    def test_password 
	u = User.new( 1 )
	u.password = 'foo'

	u2 = User.login( u.login,u.password,'arandomstring')

	assert_not_nil( u2 )

	u3 = User.login( u.login,'wrongpassword','arandomstring')
	assert_nil( u3 )
    end

end
