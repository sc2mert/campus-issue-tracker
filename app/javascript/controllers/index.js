import { application } from "./application"

import HelloController from "./hello_controller"
import MapController from "./map_controller"

application.register("hello", HelloController)
application.register("map", MapController)
