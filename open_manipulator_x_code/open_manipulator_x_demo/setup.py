from setuptools import setup

package_name = 'open_manipulator_x_demo'

setup(
    name=package_name,
    version='0.1.0',
    packages=[package_name],
    data_files=[
        ('share/ament_index/resource_index/packages', ['resource/' + package_name]),
        ('share/' + package_name, ['package.xml']),
    ],
    install_requires=['setuptools'],
    zip_safe=True,
    maintainer='semme',
    maintainer_email='semme@todo.todo',
    description='Python MoveIt demos for ROBOTIS OpenMANIPULATOR-X',
    license='Apache-2.0',
    entry_points={
        'console_scripts': [
            'move_demo = open_manipulator_x_demo.move_demo:main',
        ],
    },
)
