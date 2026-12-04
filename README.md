# Workshop: PEX
This repository contains the materials and some examples you can use to learn the basic concepts of PEX (Production EXtension) in IRIS Interoperability. Also this repository has been tested with the following OSs:

* Windows

You can find more in-depth information in https://learning.intersystems.com.

New to IRIS Interoperability framework? Have a look at [IRIS Interoperability Intro Workshop](https://github.com/intersystems-ib/workshop-interop-intro).

# What do you need to install? 
* [Git](https://git-scm.com/downloads) 
* [Docker](https://www.docker.com/products/docker-desktop) (if you are using Windows, make sure you set your Docker installation to use "Linux containers").
* [Docker Compose](https://docs.docker.com/compose/install/)
* [Visual Studio Code](https://code.visualstudio.com/download) + [InterSystems ObjectScript VSCode Extension](https://marketplace.visualstudio.com/items?itemName=daimor.vscode-objectscript)

# Setup
Build the image we will use during the workshop:

```console
$ git clone https://github.com/intersystems-ib/workshop-pex
$ cd workshop-pex
$ docker compose build
```

# Examples

## (a). FirstDemo interoperability Production
* Run the container we will use in the workshop:
```
docker compose up
```
* Then copy the InterSystems Java libraries from the *iris* container, so VS Code can resolve the PEX classes when you edit the Java code. In a VS Code Terminal type:
```console
docker cp iris:/usr/irissys/dev/java/lib/1.8/. java/lib
```
> This copies the whole folder content, so it works regardless of the jar versions shipped with your IRIS image. The jars are git-ignored and [.vscode/settings.json](.vscode/settings.json) already adds `java/lib/*.jar` to the Java classpath (requires the [Extension Pack for Java](https://marketplace.visualstudio.com/items?itemName=vscjava.vscode-java-pack)).
* Open the [Management Portal](http://localhost:52773/csp/sys/UtilHome.csp).
* Login using the default `superuser`/ `SYS` account.
* Click on [Workshop.PEX.FirstDemo.Production](http://localhost:52773/csp/user/EnsPortal.ProductionConfig.zen?PRODUCTION=Workshop.PEX.FirstDemo.Production&$NAMESPACE=USER) to access the sample interoperability production we will use. You can access also through *Interoperability > User > Configure > Production*.

## (b). Test MessageRouter + FirstOperation
* Click on `FirstOperation` Business Operation.
* Examine the *Settings* tab, pay attention to: `Class Name`,`Description` and `Basic Settings` section. What is the Class Name associated to the Business Operation?
* Click on `CLIENTID` (pass the cursor over `CLIENTID`, click at the moment you see an interrogation mark next to the cursor) a little window will pop up with a description, Where does the description come confrom? Go to VS Code , open [java/src/workshop/pex/FirstOperation.java](java/src/workshop/pex/FirstOperation.java) and check out the line related to `@FieldMetadata` above the property's defined. 
* Now let's check how the settings reach the Java class at runtime:
  * Go to *Interoperability > View > Event Log* and look for the `FirstOperation:OnInit()` entry and the one next to it: `CLIENTID: null`. The setting has no value yet, so the Java property is empty.
  * Back in the production, select `FirstOperation`, enter a value in `CLIENTID` (e.g. `4`) and click *Apply*. IRIS restarts the Business Operation to apply the new setting.
  * Refresh the *Event Log*. You will see a new `FirstOperation:OnInit()` entry followed by `CLIENTID: 4`. This is the value received by Java: IRIS assigns the settings to the public properties of the Java class before calling `OnInit()`, where `FirstOperation` logs it with `LOGINFO`.
* Click on `MessageRouter` Business Process.
* In the *Actions* tab, click on *Test*. In the *Request Type* choose `Ens.StringRequest` and enter some text in the *StringValue field*. Send the test message.
* Inspect the resulting *Visual Trace*. 
* Notice the message that receives each component and their contents.
* `Message Router` transforms a `Ens.StringRequest` to a `EnsLib.PEX.Message`. You can see the data transform here [Workshop.PEX.FirstDemo.DT.StringRequest2PEX](http://localhost:52773/csp/user/EnsPortal.DTLEditor.zen?DT=Workshop.PEX.FirstDemo.DT.StringRequest2PEX.DTL).
* `FirstOperation` is a very simple Business Operation that is implemented on Java. We will go through it in the next section.

## (c). Understanding FirstOperation and Java Gateway
* In VS Code, open [java/src/workshop/pex/FirstOperation.java](java/src/workshop/pex/FirstOperation.java). This is the actual `FirstOperation` implementation.
* Have a look at the methods and properties. Can you find where is handling the incoming `FirstMessage` request?
* Go through [iris/Dockerfile](iris/Dockerfile). This Dockerfile is responsible for:
  1) Compiling Java source code & building JAR files (`FirstDemo.jar`).
  2) Registering an External Language Server `PEXJavaServer` in IRIS, which starts and manages the Java Gateway process
  3) Resgistering PEX components
  4) Loading the ObjectScript classes and setting the production to auto-start.
* Notice that a dedicated `jgw` is no longer needed: the Java Gateway is handled by IRIS through an External Language Server (ELS). The IRIS image already includes a JDK 11 and the InterSystems Java libraries (`/usr/irissys/dev/java/lib/1.8/`, e.g. `intersystems-utils-<version>.jar`, which contains the PEX classes), so no builder stage is needed to build the image. The local copy in `java/lib` is only used by VS Code for editing.
* Inspect [docker-compose.yml](docker-compose.yml) and notice the only container we are using.

<img src="img/workshop-pex-diagram.svg" width="600px">

## (d). Adding a Business Service and Business Process
* In VS Code, open [java/src/workshop/pex/FirstService.java](java/src/workshop/pex/FirstService.java) and [java/src/workshop/pex/FirstProcess.java](java/src/workshop/pex/FirstProcess.java).
* Have a look at the methods and properties. What are doing those components?
* Can you find them in the running interoperability production?
* Try to understand what are doing `FirstService` and `FirstProcess`. Go through their implementation and *Settings* tab in the production, and finally enable them and check what happens. Check out the *Message Viewer* and *Event Logs*.

## (e). Understanding PEX Components
* In the Managemet Portal browse *Interoperability > Configure > Prodution EXtensions Components*. 
* The remote class is the one defined in an external language (in this workshop is Java) meanwhile the proxy class is the one IRIS uses to comunicate with the remote class. 
* With the Proxy class Java properties are established as own settings of the business host. And also the proxy class is linked to ELS (External Language Server), therefore proxies classes know with what remote class and ELS comunicates. 
* Have a look at the components registered, pay attention to `Remote Class Name`, `Proxy Name` and `Language` columns. What is the class used in the production? and the class defined in external lenguage?
* In VS Code, open [iris/Dockerfile](iris/Dockerfile) take a look at the part where are registered the PEX components, the proxy classes names are `FirstOperationProxy`, `FirstProcessProxy` and `FirstServiceProxy` while in the Management Portal the proxy classes name are `User.FirstOperationProxy`, `User.FirstProcessProxy` and `User.FirstServiceProxy`, this happens beacause it is not defined a package and by default IRIS uses `User.` as package. If you define a package IRIS will use it instead of `User.`.

## (f). Make some changes
* Make some changes on [FirstService.java](java/src/workshop/pex/FirstService.java), [FirstProcess.java](java/src/workshop/pex/FirstProcess.java) or [FirstOperation.java](java/src/workshop/pex/FirstOperation.java)
* If you have noticed in previous points, you would realize that properties in Java classes are transformed into components settings in IRIS. So, now add to [FirstOperation.java](java/src/workshop/pex/FirstOperation.java) a `public String ResponsePrefix` property with it is annotation using `@FieldMetadata()` (e.g. a `Description` and `Category = "Basic"`), and use it in `OnMessage` to add the prefix to the response value. To make sure the property appears as a component setting you must not define the `ExcludeFromSettings` parameter (https://docs.intersystems.com/irisforhealth20262/csp/docbook/Doc.View.cls?KEY=EPEX_hosts_adapters), also in the documentation you can see more details of the rest of the parameters.
* Compile the Java class and re-compile the container using `docker compose build` and run again.
> Why do you need to rebuild the image for a Java change? The settings of a business host come from its **proxy class**, and the proxy is generated when the component is registered (`RegisterComponent` in [iris/Dockerfile](iris/Dockerfile)). Compiling the Java code only updates `FirstDemo.jar`; the new setting appears because the build registers the components again with `pOverwrite = 1`, which regenerates the proxy classes with the new properties.
* Test your changes: you should be able to see the new `ResponsePrefix` setting with its description in the `FirstOperation` *Settings* tab. Give it a value, and check the response in the *Visual Trace*.


# Explore more complex scenarios
Have a look at those great examples on using PEX with InterSystems IRIS:
* https://github.com/intersystems-community/irisdemo-demo-kafka


