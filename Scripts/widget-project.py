"""Generate the local Xcode project used to build the WidgetKit extension."""
import pathlib
import plistlib
import sys

root, project = map(pathlib.Path, sys.argv[1:])
objects = {}


def add(isa, **fields):
    key = f'{len(objects) + 1:024X}'
    objects[key] = dict(isa=isa, **fields)
    return key


def configuration(settings):
    config = add('XCBuildConfiguration', name='Release', buildSettings=settings)
    return add('XCConfigurationList', buildConfigurations=[config],
               defaultConfigurationIsVisible='0', defaultConfigurationName='Release')


source_refs = [add('PBXFileReference', sourceTree='<absolute>', path=str(root / path))
               for path in ['Catalog/LinkCatalog.swift', 'Catalog/WidgetRoute.swift', 'Widget/KonnektorenWidget.swift']]
resource = add('PBXFileReference', sourceTree='<absolute>', path=str(root / 'Resources/links.json'))
product = add('PBXFileReference', sourceTree='BUILT_PRODUCTS_DIR',
              explicitFileType='wrapper.app-extension', path='KonnektorenWidget.appex')
products = add('PBXGroup', name='Products', sourceTree='<group>', children=[product])
main = add('PBXGroup', sourceTree='<group>', children=[*source_refs, resource, products])
sources = add('PBXSourcesBuildPhase', buildActionMask='2147483647', runOnlyForDeploymentPostprocessing='0',
              files=[add('PBXBuildFile', fileRef=ref) for ref in source_refs])
resources = add('PBXResourcesBuildPhase', buildActionMask='2147483647', runOnlyForDeploymentPostprocessing='0',
                files=[add('PBXBuildFile', fileRef=resource)])
target = add('PBXNativeTarget', name='KonnektorenWidget', productName='KonnektorenWidget',
             productType='com.apple.product-type.app-extension', productReference=product,
             buildPhases=[sources, resources], dependencies=[], buildRules=[],
             buildConfigurationList=configuration(dict(
                 PRODUCT_NAME='KonnektorenWidget', PRODUCT_BUNDLE_IDENTIFIER='help.konnektoren.dashboard.widget',
                 GENERATE_INFOPLIST_FILE='YES', INFOPLIST_FILE=str(project.parent / 'Widget-Info.plist'),
                 SWIFT_VERSION='5.0', APPLICATION_EXTENSION_API_ONLY='YES', SKIP_INSTALL='YES',
                 ENABLE_APP_SANDBOX='YES', CODE_SIGN_IDENTITY='-', CODE_SIGN_STYLE='Manual',
                 MARKETING_VERSION='1.0', CURRENT_PROJECT_VERSION='5')))
root_object = add('PBXProject', mainGroup=main, productRefGroup=products, targets=[target],
                  compatibilityVersion='Xcode 14.0', projectDirPath='', projectRoot='',
                  buildConfigurationList=configuration(dict(SDKROOT='macosx', MACOSX_DEPLOYMENT_TARGET='14.0')))
project.mkdir(parents=True, exist_ok=True)
(project / 'project.pbxproj').write_bytes(plistlib.dumps(dict(archiveVersion='1', objectVersion='56',
                                                           objects=objects, rootObject=root_object)))
(project.parent / 'Widget-Info.plist').write_bytes(plistlib.dumps(dict(
    CFBundleDisplayName='Konnektoren',
    NSExtension=dict(NSExtensionPointIdentifier='com.apple.widgetkit-extension'))))
