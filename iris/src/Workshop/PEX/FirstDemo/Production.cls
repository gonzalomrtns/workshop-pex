Class Workshop.PEX.FirstDemo.Production Extends Ens.Production
{

XData ProductionDefinition
{
<Production Name="Workshop.PEX.FirstDemo.Production" TestingEnabled="true" LogGeneralTraceEvents="false">
  <Description>Una Proucción de Demo para PEX</Description>
  <ActorPoolSize>2</ActorPoolSize>
  <Setting Target="Adapter" Name="ShutdownTimeout">20</Setting>
  <Item Name="FirstOperation" Category="" ClassName="User.FirstOperationProxy" PoolSize="1" Enabled="true" Foreground="false" Comment="" LogTraceEvents="true" Schedule="">
  </Item>
  <Item Name="MessageRouter" Category="" ClassName="EnsLib.MsgRouter.RoutingEngine" PoolSize="1" Enabled="true" Foreground="false" Comment="" LogTraceEvents="false" Schedule="">
    <Setting Target="Host" Name="BusinessRuleName">Workshop.PEX.FirstDemo.MessageRouterRoutingRule</Setting>
    <Setting Target="Host" Name="ResponseFrom">FirstOperation</Setting>
  </Item>
  <Item Name="FirstService" Category="" ClassName="User.FirstServiceProxy" PoolSize="1" Enabled="false" Foreground="false" Comment="" LogTraceEvents="false" Schedule="">
    <Setting Target="Host" Name="TargetConfigName">FirstProcess</Setting>
  </Item>
  <Item Name="FirstProcess" Category="" ClassName="User.FirstProcessProxy" PoolSize="1" Enabled="false" Foreground="false" Comment="" LogTraceEvents="false" Schedule="">
    <Setting Target="Host" Name="TargetConfigName">FirstOperation</Setting>
  </Item>
</Production>
}

}
