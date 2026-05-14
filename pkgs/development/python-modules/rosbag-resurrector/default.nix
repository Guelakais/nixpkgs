{
  lib,
  buildNpmPackage,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  setuptools,

  # dependencies
  duckdb,
  fastapi,
  h5py,
  httpx,
  mcap,
  mcap-ros2-support,
  numpy,
  pandas,
  pillow,
  plotly,
  polars,
  pyarrow,
  rich,
  typer,
  uvicorn,
  websockets,

  # tests
  psutil,
  pytest-asyncio,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "rosbag-resurrector";
  version = "0.9.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "vikramnagashoka";
    repo = "rosbag-resurrector";
    tag = "v${finalAttrs.version}";
    hash = "sha256-r1GwP9ObqtOTkQ41h4+GbiNgTfepvKhGywRv8/wPgk4=";
  };

  #The Prebuild dashboard was not functional
  postPatch = ''
    rm -rf resurrector/dashboard/static
    cp -r ${finalAttrs.passthru.dashboard} resurrector/dashboard/static
  '';

  build-system = [ setuptools ];

  dependencies = [
    duckdb
    fastapi
    h5py
    httpx
    mcap
    mcap-ros2-support
    numpy
    pandas
    pillow
    plotly
    polars
    pyarrow
    rich
    typer
    uvicorn
    websockets
  ];

  nativeCheckInputs = [
    psutil
    pytest-asyncio
    pytestCheckHook
  ];

  disabledTests = [
    # Flaky in the Nix sandbox: bridge subprocess may not bind/listen within the 10s startup timeout
    "bridge_keeps_serving_past_a_pipe_buffer_of_access_log"
    "start_works_when_log_dir_cannot_be_created"
    "bridge_streams_what_it_can_with_the_loaded_definitions"
  ];

  pythonImportsCheck = [ "resurrector" ];

  passthru = {
    # this dashboard appears if you write resurrector dashboard
    # It's not really functional without rosbag-resurrector
    dashboard = buildNpmPackage {
      pname = "rosbag-resurrector-dashboard";
      inherit (finalAttrs) version src;

      sourceRoot = "${finalAttrs.src.name}/resurrector/dashboard/app";

      npmDepsHash = "sha256-n1oPgRiC5UKeFVZQVh6l1x5CqUXf5PqmI1yUpA+yziY=";

      preBuild = ''
        chmod -R u+w ..
        mkdir -p ../static
      '';

      installPhase = ''
        runHook preInstall
        cp -r ../static $out
        runHook postInstall
      '';
    };

    tests = {
      flaky = finalAttrs.finalPackage.overrideAttrs {
        disabledTests = [ ];
        enabledTests = [
          "bridge_keeps_serving_past_a_pipe_buffer_of_access_log"
          "start_works_when_log_dir_cannot_be_created"
          "bridge_streams_what_it_can_with_the_loaded_definitions"
        ];
      };
    };
  };

  meta = {
    changelog = "https://github.com/vikramnagashoka/rosbag-resurrector/releases/tag/${finalAttrs.src.tag}";
    description = "Pandas-like analysis for robotics bag files with health checks, sync, ML export, semantic search, and WebSocket bridge";
    homepage = "https://github.com/vikramnagashoka/rosbag-resurrector/";
    downloadPage = "https://github.com/vikramnagashoka/rosbag-resurrector/";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ guelakais ];
    mainProgram = "resurrector";
  };
})
