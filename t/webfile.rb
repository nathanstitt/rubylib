require 'webfile'
require 'test/unit'
require 'db'
require 'util'

class WebFile_test < Test::Unit::TestCase

    def test_file_type
	res = DB.instance.exec( 'select id,name from file_type limit 1' )

	id = res.getvalue( 0,0 ).to_i
	name = res.getvalue( 0,1 )

	assert_equal( FileType.find( name ).db_pk, id )

	assert_equal( 2, FileType.all.length )
    end

    def test_file_type_find
	ft = FileType.find( 'RGB Thumbnail' )
	assert_not_equal( ft, nil )
	assert_equal( ft.name, 'RGB Thumbnail' )

	ft = FileType.find( 'RGB Medium' )
	assert_not_equal( ft, nil )
	assert_equal( ft.name, 'RGB Medium' )

    end

    def test_web_file
	res = DB.instance.exec( 'select id,name from file_type limit 1' )

	id = res.getvalue( 0,0 ).to_i
	name = res.getvalue( 0,1 )

	io = File.open("/home/nas/code/allmedweb/www/img/roses.jpg", "r")
	ft = FileType.find( 'RGB Medium' )
	assert_not_equal( ft, nil )
	wf = WebFile.new( io,ft,'Roses','temp.jpg' )
	id = wf.db_pk

	assert_equal( ft.db_pk, wf.get_type.db_pk )
	assert_equal( wf.descrip, 'Roses' )

	wf2 = WebFile.new( id )
	assert_equal( wf.db_pk, wf2.db_pk )
    end



end
