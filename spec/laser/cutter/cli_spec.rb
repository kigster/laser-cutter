# frozen_string_literal: true

RSpec.describe 'laser-cutter', type: :aruba do
  let(:box) { '-b 4x3x2/0.125/0.5' }

  describe 'without arguments' do
    before { run_command_and_stop('laser-cutter') }

    it 'lists the commands and exits 0' do
      expect(last_command_started).to have_output(/generate.*page-sizes.*examples.*help/m)
    end

    it 'wraps help at 100 columns or fewer' do
      expect(last_command_started.output.lines.map { |line| line.chomp.length }.max).to be <= 100
    end
  end

  describe 'the width of help' do
    { 200 => 100, 80 => 74, 0 => 84, nil => 84 }.each do |columns, width|
      it "is #{width} on a terminal #{columns.inspect} columns wide" do
        expect(Laser::Cutter::CLI.help_width(columns)).to eq(width)
      end
    end
  end

  describe 'help' do
    it 'prints the top-level help' do
      run_command_and_stop('laser-cutter help')
      expect(last_command_started).to have_output(/COMMANDS/)
    end

    it 'describes the completion command' do
      run_command_and_stop('laser-cutter help')
      expect(last_command_started).to have_output(/completion\s+Generates auto-complete for BASH or ZSH/)
    end

    # In-process, dry-cli names the program after the process: rspec.
    it 'shows the shell the completion command takes' do
      run_command_and_stop('laser-cutter help completion')
      expect(last_command_started).to have_output(/completion SHELL \[OPTIONS\]/)
    end

    it 'explains one command' do
      run_command_and_stop('laser-cutter help generate')
      expect(last_command_started).to have_output(/-H, --height=VALUE/)
    end
  end

  describe 'version' do
    %w[version -V --version].each do |argument|
      it "answers to #{argument}" do
        run_command_and_stop("laser-cutter #{argument}")
        expect(last_command_started.stdout).to eq("#{Laser::Cutter::VERSION}\n")
      end
    end
  end

  describe 'examples' do
    it 'shows how to generate a box' do
      run_command_and_stop('laser-cutter examples')
      expect(last_command_started).to have_output(/laser-cutter generate -b 3x2x2/)
    end
  end

  describe 'page-sizes' do
    it 'lists the sizes in inches' do
      run_command_and_stop('laser-cutter page-sizes')
      expect(last_command_started).to have_output(/B10:\s+1\.2\s+x\s+1\.7/)
    end

    it 'lists the sizes in millimeters' do
      run_command_and_stop('laser-cutter page-sizes -u mm')
      expect(last_command_started).to have_output(/B10:\s+31\.0\s+x\s+44\.0/)
    end
  end

  describe 'completion' do
    it 'prints a zsh completion script' do
      run_command_and_stop('laser-cutter completion zsh')
      expect(last_command_started).to have_output(/laser-cutter/)
    end
  end

  describe 'generate' do
    it 'writes a PDF by default' do
      run_command_and_stop("laser-cutter generate #{box} -o box.pdf")
      expect(read('box.pdf').first).to start_with('%PDF')
    end

    it 'reports one unit of progress per line drawn' do
      run_command_and_stop("laser-cutter generate #{box} -o box.pdf")
      expect(last_command_started).to have_output(%r{Drawing box\.pdf 328/328})
    end

    it 'draws the info box as wide as help' do
      run_command_and_stop("laser-cutter generate #{box} -o box.pdf")
      info = last_command_started.stdout.split('┌─ Success').first
      expect(info.lines.map { |line| line.chomp.length }.max).to eq(Laser::Cutter::CLI.help_width)
    end

    it 'draws the info box 100 wide in a terminal 200 columns wide' do
      set_environment_variable('COLUMNS', '200')
      run_command_and_stop("laser-cutter generate #{box} -o box.pdf")
      info = last_command_started.stdout.split('┌─ Success').first
      expect(info.lines.map { |line| line.chomp.length }.max).to eq(100)
    end

    # Wide enough for any working directory Aruba picks, which 80 columns are not.
    it 'keeps the path of the file on one line' do
      set_environment_variable('COLUMNS', '200')
      run_command_and_stop("laser-cutter generate #{box} -o box.pdf")
      expect(last_command_started.stdout).to include(expand_path('box.pdf'))
    end

    it 'opens with an info box that names the gem and the dimensions' do
      run_command_and_stop("laser-cutter generate #{box} -o box.pdf")
      expect(last_command_started.stdout).to match(/─ Info ─.*Laser-Cutter \(ruby gem\) Version #{Laser::Cutter::VERSION}, ©/m)
        .and match(/Width:\s+4\.0 in.*Height:\s+3\.0 in.*Depth:\s+2\.0 in.*Notch:\s+0\.5 in.*Format: PDF/m)
    end

    it 'closes with a success box that gives the path of the file' do
      set_environment_variable('COLUMNS', '200')
      run_command_and_stop("laser-cutter generate #{box} -f svg -o box.svg")
      expect(last_command_started.stdout).to match(/─ Info ─.*─ Success ─.*Generated SVG file:.*box\.svg/m)
    end

    it 'writes an SVG, whatever the case of the format' do
      run_command_and_stop("laser-cutter generate #{box} -f SVG -o box.svg")
      expect(read('box.svg').join).to include('<svg', '<line').and include('viewBox="0 0 9.2012 11.5512"')
    end

    describe 'a sloped box' do
      let(:sloped) { '-b 4x3x5/0.25/0.6 --slope 45 --front-height 1' }

      it 'writes a PDF' do
        run_command_and_stop("laser-cutter generate #{sloped} -o box.pdf")
        expect(read('box.pdf').first).to start_with('%PDF')
      end

      it 'writes an SVG with lines along the slope' do
        run_command_and_stop("laser-cutter generate #{sloped} -f svg -o box.svg")
        expect(read('box.svg').join).to match(/<line x1="(?<x1>[\d.]+)" y1="(?<y1>[\d.]+)" x2="(?!\k<x1>")[\d.]+" y2="(?!\k<y1>")[\d.]+"/)
      end

      it 'names the front height and the slope among the dimensions' do
        run_command_and_stop("laser-cutter generate #{sloped} -o box.pdf")
        expect(last_command_started.stdout).to match(/Depth:\s+5\.0 in.*Front:\s+1\.0 in.*Slope:\s+45\.0°.*Lid:\s+full/m)
      end

      it 'lays a plain lid on the slope' do
        run_command_and_stop("laser-cutter generate #{sloped} --lid plain -o box.pdf")
        expect(last_command_started.stdout).to match(/Slope:\s+45\.0°.*Lid:\s+plain.*─ Success ─/m)
      end

      {
        '--slope 45'                             => /front_height is required with slope, but missing/,
        '--front-height 1'                       => /front_height is the front of a sloped box, so it needs a slope/,
        '--slope 45 --front-height 1 --lid back' => /lid cannot be "back" with a slope, but must be one of: full, plain/,
        '--slope 10 --front-height 1'            => /10\.0° slope from 1\.0 up to 3\.0 needs a depth of 11\.343/,
        '--slope 95 --front-height 1'            => /slope must be between 0 and 90 degrees, got 95\.0/
      }.each do |arguments, message|
        it "fails on #{arguments}" do
          set_environment_variable('COLUMNS', '200')
          run_command_and_stop("laser-cutter generate -b 4x3x5/0.25/0.6 #{arguments} -o box.pdf", fail_on_error: false)
          expect(last_command_started).to have_exit_status(1)
          expect(last_command_started.stderr).to match(/─ Error ─/).and match(message)
        end
      end

      it 'says in the help which lid a slope cannot take' do
        run_command_and_stop('laser-cutter generate --help')
        expect(last_command_started.stdout.gsub(/\s+/, ' ')).to include('into the back wall only (not with --slope)')
      end

      it 'explains --slope and --front-height in the help' do
        run_command_and_stop('laser-cutter generate --help')
        expect(last_command_started).to have_output(/--slope.*--front-height/m)
      end
    end

    it 'draws the box without kerf as well with --inside-box' do
      run_command_and_stop("laser-cutter generate #{box} --inside-box -o box.pdf")
      expect(last_command_started).to have_output(%r{Drawing box\.pdf 656/656})
    end

    it 'takes each dimension as its own option, in millimeters' do
      run_command_and_stop('laser-cutter generate -u mm -w 70 -H 20 -d 50 -t 4.3 -n 5 -f svg -o box.svg')
      expect(read('box.svg').first).to match(/width="[\d.]+mm"/)
    end

    it 'prints the configuration with --verbose' do
      run_command_and_stop("laser-cutter generate #{box} -o box.pdf -v")
      expect(last_command_started).to have_output(/"thickness": 0\.125/)
    end

    it 'saves the configuration, and reads it back' do
      run_command_and_stop("laser-cutter generate #{box} -o box.pdf -W settings.json")
      expect(JSON.parse(read('settings.json').join)).to include('width' => 4.0, 'notch' => 0.5)

      run_command_and_stop('laser-cutter generate -R settings.json -f svg -o again.svg')
      expect(read('again.svg').join).to include('viewBox="0 0 9.2012 11.5512"')
    end

    it 'prints the configuration to STDOUT when saving to -' do
      run_command_and_stop("laser-cutter generate #{box} -o box.pdf -W -")
      expect(last_command_started).to have_output(/"depth": 2\.0/)
    end

    { 'plain' => 224, 'back' => 260, 'full' => 328 }.each do |lid, lines|
      it "draws #{lines} lines for a #{lid} lid" do
        run_command_and_stop("laser-cutter generate #{box} --lid #{lid} -o box.pdf")
        expect(last_command_started).to have_output(%r{Lid:\s+#{lid}.*Drawing box\.pdf #{lines}/#{lines}}m)
      end
    end

    { '3x3x3' => [3.0, 3.0, 3.0], '9x4x9' => [9.0, 4.0, 9.0] }.each do |size, dimensions|
      it "generates a #{size} inch storage box with a removable lid" do
        run_command_and_stop("laser-cutter generate -u in -b #{size}/0.125 --lid plain -o storage.pdf -W settings.json")

        expect(last_command_started).to have_exit_status(0)
        expect(read('storage.pdf').first).to start_with('%PDF')
        expect(JSON.parse(read('settings.json').join)).to include(
          'width' => dimensions[0], 'height' => dimensions[1], 'depth' => dimensions[2],
          'thickness' => 0.125, 'units' => 'in', 'lid' => 'plain'
        )
      end
    end

    it 'keeps the lid a saved configuration asks for' do
      run_command_and_stop("laser-cutter generate #{box} -L plain -o box.pdf -W settings.json")
      expect(JSON.parse(read('settings.json').join)).to include('lid' => 'plain')

      run_command_and_stop('laser-cutter generate -R settings.json -o again.pdf')
      expect(last_command_started).to have_output(%r{Drawing again\.pdf 224/224})
    end

    it 'opens the file with --open' do
      allow_any_instance_of(Laser::Cutter::CLI::Generate).to receive(:system)
      run_command_and_stop("laser-cutter generate #{box} -o box.pdf --open")
      expect(last_command_started).to have_exit_status(0)
    end

    context 'when it cannot run' do
      it 'fails without a file' do
        run_command_and_stop("laser-cutter generate #{box}", fail_on_error: false)
        expect(last_command_started).to have_exit_status(1)
        expect(last_command_started.stderr).to match(/─ Error ─.*file is required/m)
        expect(last_command_started.stdout).to be_empty
      end

      it 'draws the error box as wide as help' do
        run_command_and_stop("laser-cutter generate #{box}", fail_on_error: false)
        expect(last_command_started.stderr.lines.map { |line| line.chomp.length }.max).to eq(Laser::Cutter::CLI.help_width)
      end

      # Aruba's streams are not a tty, like a pipe: boxes must still follow the terminal.
      { '200' => 100, '60' => 54 }.each do |columns, width|
        it "draws the error box #{width} wide in a terminal #{columns} columns wide" do
          set_environment_variable('COLUMNS', columns)
          run_command_and_stop("laser-cutter generate #{box}", fail_on_error: false)
          expect(last_command_started.stderr.lines.map { |line| line.chomp.length }.max).to eq(width)
        end
      end

      it 'fails on an unknown format' do
        run_command_and_stop("laser-cutter generate #{box} -f dxf -o box.dxf", fail_on_error: false)
        expect(last_command_started).to have_output(/unknown format "dxf", expected one of: pdf, svg/)
      end

      it 'fails on an unknown lid' do
        run_command_and_stop("laser-cutter generate #{box} --lid sliding -o box.pdf", fail_on_error: false)
        expect(last_command_started).to have_exit_status(1)
        expect(last_command_started.stderr).to match(/was called with arguments.*--lid sliding/)
      end

      it 'fails on an unknown lid in a saved configuration' do
        write_file('settings.json', '{"box": "4x3x2/0.125/0.5", "lid": "sliding"}')
        run_command_and_stop('laser-cutter generate -R settings.json -o box.pdf', fail_on_error: false)
        expect(last_command_started.stderr).to match(/─ Error ─.*lid is "sliding", but must be one of: full, back, plain/m)
      end

      it 'fails on a missing configuration file' do
        run_command_and_stop('laser-cutter generate -R nothing.json -o box.pdf', fail_on_error: false)
        expect(last_command_started).to have_output(/cannot read the configuration from nothing\.json/)
      end

      it 'prints the backtrace with --verbose' do
        run_command_and_stop("laser-cutter generate #{box} -f dxf -o box.dxf -v", fail_on_error: false)
        expect(last_command_started).to have_output(/renderer\.rb/)
      end
    end
  end
end
