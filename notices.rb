
require 'postgres'

module NAS

class Notices


    attr_reader  :num_days, :begining, :ending, :title, :location, :description

    def initialize( row )
	@attending = true if row[0] && ! row[0].empty?
	@num_days=row[1].to_i
	@begining=Time.at( row[2].to_i )
	@ending=Time.at( row[3].to_i )
	@title=row[4]
	@location=row[5]
	@description=row[6] ? row[6] : ''
    end

    def attending?
	@attending
    end

    def Notices.current
	conn = PGconn.connect( '192.168.1.1', -1, nil,nil, 'intranet', 'www-data', '' )
	sql = "SELECT  event_category, date_part( 'day', ( event_end + interval '1 day' ) - event_start), extract(epoch from event_start),extract(epoch from event_end),event_title,event_location,event_description from kronolith_events where calendar_id='Shows' and event_end> now() order by event_start"
	res = conn.exec( sql )
	res.result.each do |tupl|
	    yield Notices.new( tupl )
	end
    end



end



end
