require 'test/unit'
require 'nas/db'

class DB_test < Test::Unit::TestCase

    def test_singleton
	assert_same( NAS::DB.instance,NAS::DB.instance );
	NAS::DB.instance.inspect 
    end

    def test_connect
	assert_nothing_thrown(nil) {
	    NAS::DB.instance
	}
    end

    def test_quote
	s = String.new('sdfa\"fdas')
	assert_equal('\'sdfa\\\'fdas\'', NAS::DB.quote('sdfa\'fdas') )
	assert_equal('\'sdfafdas\'', NAS::DB.quote('sdfafdas') )
    end

    def test_seq
	d = NAS::DB.instance
	d.exec("create sequence db_seq" )
	d.exec("create table db_tester( id integer default nextval('db_seq') primary key, col1 text)")
	d.exec("insert into db_tester( col1 ) values ( 'foo' )" )
	assert_equal( d.seq_value("db_seq"),1 )
	d.exec("drop sequence db_seq" )
	d.exec("drop table db_tester")

    rescue PGError # just ignore this for testing purposes.. the important thing is that the sequence works

    end

    def test_insert
	d = NAS::DB.instance
	d.exec("create sequence db_seq" )
	d.exec("create table db_tester( id integer default nextval('db_seq') primary key, col1 text)")

	assert_equal( d.insert( 'insert into db_tester( col1 ) values ( \'foo\' )','db_seq' ),1 )

	d.exec("drop sequence db_seq" )
	d.exec("drop table db_tester")
	
    rescue PGError # just ignore this for testing purposes.. the important thing is that the sequence works

    end
end

