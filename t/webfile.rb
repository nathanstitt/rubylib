require 'test/unit'
require 'nas/webfile'
require 'nas/db'
require 'nas/util'

class WebFile_test < Test::Unit::TestCase

    def test_file_type
	res = NAS::DB.instance.exec( 'select id,name from file_type limit 1' )

	id = res.getvalue( 0,0 ).to_i
	name = res.getvalue( 0,1 )

	assert_equal( NAS::FileType.find( name ).db_pk, id )


    end

    def test_file_type_find
	ft = NAS::FileType.find( 'RGB Thumbnail' )
	assert_not_equal( ft, nil )
	assert_equal( ft.name, 'RGB Thumbnail' )

	ft = NAS::FileType.find( 'RGB Medium' )
	assert_not_equal( ft, nil )
	assert_equal( ft.name, 'RGB Medium' )

    end

    def test_web_file
	res = NAS::DB.instance.exec( 'select id,name from file_type limit 1' )

	id = res.getvalue( 0,0 ).to_i
	name = res.getvalue( 0,1 )

	io = File.open("/home/nas/code/allmedweb/www/img/roses.jpg", "r")
	ft = NAS::FileType.find( 'RGB Medium' )
	assert_not_equal( ft, nil )
	wf = NAS::WebFile.new( io,ft,'Roses','temp.jpg' )
	id = wf.db_pk

	assert_equal( ft.db_pk, wf.get_type.db_pk )
	assert_equal( wf.descrip, 'Roses' )

	wf2 = NAS::WebFile.new( id )
	assert_equal( wf.db_pk, wf2.db_pk )
    end



end
